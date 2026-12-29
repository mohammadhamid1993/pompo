import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'order_screen.dart';
import 'vehicles_screen.dart';

Future<void> openBooking(BuildContext context, WidgetRef ref) async {
  final navigator = Navigator.of(context);
  if (!await ensureSignedIn(context, ref)) return;
  final id = await navigator.push(
    MaterialPageRoute<String>(builder: (_) => const BookingScreen()),
  );
  if (id == null) return;
  await navigator.push(
    MaterialPageRoute<void>(builder: (_) => OrderScreen(id)),
  );
}

/// Car and services, then a time, then the bill. Closes with the order's id.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});
  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> with Submitting {
  static const _maxPhotos = 6;
  final _key = RetryKey();
  int _step = 0;
  String? _vehicleId;
  final Set<String> _services = {};
  int? _start;
  final Cart _cart = {};
  final List<({String id, Uint8List bytes})> _photos = [];
  bool _freeWash = false;

  /// Goes up when the price has to be asked for again.
  int _attempt = 0;

  void _toggle(WashService service, Catalog catalog) => setState(() {
    _start = null;
    _freeWash = false;
    toggleService(_services, service, catalog.services);
  });

  Map<String, Object?> _basket() => {
    'serviceIds': _services.toList()..sort(),
    'products': cartLines(_cart),
    'freeWash': _freeWash,
  };

  Future<void> _addPhoto() async {
    final api = ref.read(apiProvider);
    final bytes = await pickPicture(context);
    if (bytes == null || !mounted) return;
    await submit(() async {
      final id = await api.uploadPhoto(bytes);
      _photos.add((id: id, bytes: bytes));
    });
  }

  Future<void> _confirm(
    Vehicle vehicle,
    Bill bill,
    String? coupon,
    SlotQuery query,
  ) async {
    final api = ref.read(apiProvider);
    final request = {
      ..._basket(),
      'vehicleId': vehicle.id,
      'start': _start,
      'photoIds': [for (final photo in _photos) photo.id],
      'coupon': ?coupon,
      'expectedTotal': bill.total,
    };
    Order? order;
    String? refused;
    await submit(() async {
      try {
        order = await api.book(request, _key.of(request));
      } on ApiException catch (error) {
        refused = error.code;
        rethrow;
      }
    });
    if (!mounted) return;
    if (order case final order?) {
      ref
        ..invalidate(ordersProvider)
        ..invalidate(garageProvider)
        ..invalidate(loyaltyProvider)
        ..invalidate(productsProvider);
      say(context, AppTexts.of(context).booked);
      return Navigator.of(context).pop(order.id);
    }
    // Offline changes nothing: the same request can simply be sent again.
    if (refused == ApiException.offline) return;
    if (refused == 'SLOT_TAKEN') {
      ref.invalidate(slotsProvider(query));
      setState(() {
        _start = null;
        _step = 1;
      });
      return;
    }
    ref
      ..invalidate(catalogProvider)
      ..invalidate(productsProvider)
      ..invalidate(loyaltyProvider);
    setState(() => _attempt++);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final catalog = ref.watch(catalogProvider);
    final garage = ref.watch(garageProvider);
    // Kept alive while choosing, so going back and forth asks once.
    ref
      ..watch(loyaltyProvider)
      ..watch(productsProvider);
    final vehicles = garage.value?.vehicles ?? const <Vehicle>[];
    final vehicle =
        vehicles.where((v) => v.id == _vehicleId).firstOrNull ??
        (vehicles.length == 1 ? vehicles.single : null);
    final query = catalog.value == null || vehicle == null || _services.isEmpty
        ? null
        : (
            classCode: vehicle.classCode,
            services: servicesKey(_services, catalog.requireValue.services),
          );
    final step = query == null ? 0 : _step;
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _step = step - 1);
      },
      child: FormPage(
        mood: const [BomboMood.dirty, BomboMood.look, BomboMood.wink][step],
        title: [texts.bookWash, texts.chooseTime, texts.confirmBooking][step],
        bottom: switch (step) {
          0 => BomboButton(
            label: texts.next,
            onPressed: query == null ? null : () => setState(() => _step = 1),
          ),
          1 => BomboButton(
            label: texts.next,
            onPressed: _start == null ? null : () => setState(() => _step = 2),
          ),
          _ => null,
        },
        children: [
          if (step == 1)
            if (anyProblem(texts.error) case final text?) BomboProblem(text),
          switch (step) {
            0 => AsyncBody(
              catalog,
              onRetry: () => ref.invalidate(catalogProvider),
              builder: (catalog) => AsyncBody(
                garage,
                onRetry: () => ref.invalidate(garageProvider),
                builder: (garage) => _choices(texts, catalog, garage, vehicle),
              ),
            ),
            1 => AsyncBody(
              ref.watch(slotsProvider(query!)),
              onRetry: () => ref.invalidate(slotsProvider(query)),
              builder: (slots) => TimePicker(
                slots: slots,
                value: _start,
                onChanged: (start) => setState(() => _start = start),
              ),
            ),
            _ => _summary(texts, vehicle!, query!),
          },
        ],
      ),
    );
  }

  Widget _choices(
    AppTexts texts,
    Catalog catalog,
    Garage garage,
    Vehicle? vehicle,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(texts.chooseCar, style: BomboText.h2),
        for (final car in garage.vehicles)
          BomboChoice(
            selected: car == vehicle,
            onTap: () => setState(() {
              _vehicleId = car.id;
              _start = null;
              _services.removeWhere(
                (id) => !catalog.services.any(
                  (s) => s.id == id && s.prices.containsKey(car.classCode),
                ),
              );
            }),
            child: VehicleTile(car),
          ),
        for (final plate in garage.openClaims) Text(texts.claimWaiting(plate)),
        TextButton(
          onPressed: () => openVehicle(context),
          child: Text(texts.addCar),
        ),
        if (vehicle != null) ...[
          Text(texts.chooseServices, style: BomboText.h2),
          ServicePicker(
            services: catalog.services,
            classCode: vehicle.classCode,
            chosen: _services,
            onTap: (service) => _toggle(service, catalog),
          ),
        ],
      ],
    );
  }

  Widget _summary(AppTexts texts, Vehicle vehicle, SlotQuery query) {
    final all = ref.watch(productsProvider).value;
    keepSold(_cart, all);
    final products = [
      for (final product in all ?? const <Product>[])
        if (product.stock > 0 || (_cart[product.id] ?? 0) > 0) product,
    ];
    final freeWashes = ref.watch(loyaltyProvider).value?.freeWashes ?? 0;
    final hasWash =
        ref
            .watch(catalogProvider)
            .value
            ?.services
            .any((s) => s.isWash && _services.contains(s.id)) ??
        false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        BomboCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VehicleTile(vehicle),
              const SizedBox(height: 8),
              Text(
                '${texts.dayOf(_start!)} · ${clockOf(_start!)}',
                style: BomboText.h2,
              ),
            ],
          ),
        ),
        if (freeWashes > 0 && hasWash)
          BomboChoice(
            selected: _freeWash,
            onTap: () => setState(() => _freeWash = !_freeWash),
            child: Row(
              spacing: 12,
              children: [
                const BomboIcon('gift', color: BomboColors.berry),
                Expanded(child: Text(texts.useFreeWash, style: BomboText.h3)),
                if (_freeWash) const BomboIcon('check'),
              ],
            ),
          ),
        Text(texts.addPhotos, style: BomboText.h3),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final photo in _photos)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Image.memory(
                      photo.bytes,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                      cacheWidth: 264,
                    ),
                  ),
                  BomboRoundButton(
                    icon: 'close',
                    tooltip: texts.removePhoto,
                    onPressed: () => setState(() => _photos.remove(photo)),
                  ),
                ],
              ),
            if (_photos.length < _maxPhotos)
              BomboChoice(
                selected: false,
                onTap: busy ? () {} : _addPhoto,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    const BomboIcon('camera', color: BomboColors.deep),
                    Flexible(child: Text(texts.addPhoto)),
                  ],
                ),
              ),
          ],
        ),
        if (products.isNotEmpty) ...[
          Text(texts.addProducts, style: BomboText.h3),
          ProductList(
            products: products,
            cart: _cart,
            onChanged: (id, n) => setState(() => _cart[id] = n),
          ),
        ],
        LiveBill(
          basket: {
            ..._basket(),
            'classCode': vehicle.classCode,
            'start': _start,
          },
          attempt: _attempt,
          quote: ref.read(apiProvider).quote,
          builder: (bill, coupon, {required settled}) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(texts.payAtStation, textAlign: TextAlign.center),
              if (anyProblem(texts.error) case final text?) BomboProblem(text),
              BomboButton(
                label: busy || !settled ? texts.loading : texts.confirmBooking,
                onPressed: busy || !settled
                    ? null
                    : () => _confirm(vehicle, bill, coupon, query),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'order_screen.dart';
import 'shop_screen.dart';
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
  int _day = 0;
  int? _start;
  final Cart _cart = {};
  final List<({String id, Uint8List bytes})> _photos = [];
  bool _freeWash = false;
  Future<Bill>? _bill;

  /// In the catalogue's order, so equal choices ask the same question.
  String _servicesKey(Catalog catalog) =>
      catalog.services.map((s) => s.id).where(_services.contains).join(',');

  void _toggle(WashService service, Catalog catalog) => setState(() {
    _start = null;
    _freeWash = false;
    if (_services.remove(service.id)) return;
    _services
      ..removeAll(service.includes)
      ..removeWhere(
        (id) => catalog.services.any(
          (s) => s.id == id && s.includes.contains(service.id),
        ),
      )
      ..add(service.id);
  });

  Map<String, Object?> _basket() => {
    'serviceIds': _services.toList()..sort(),
    'products': cartLines(_cart),
    'freeWash': _freeWash,
  };

  void _price(Vehicle vehicle) => setState(() {
    _bill = ref.read(apiProvider).quote({
      ..._basket(),
      'classCode': vehicle.classCode,
    });
  });

  Future<void> _addPhoto() async {
    final api = ref.read(apiProvider);
    final XFile? file;
    try {
      // Shrunk on the phone: a clear photo of a car needs no more.
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 75,
      );
    } on Exception {
      if (mounted) say(context, AppTexts.of(context).errorPhoto);
      return;
    }
    if (file == null) return;
    final bytes = await file.readAsBytes();
    await submit(() async {
      final id = await api.uploadPhoto(bytes);
      _photos.add((id: id, bytes: bytes));
    });
  }

  Future<void> _confirm(Vehicle vehicle, Bill bill, SlotQuery query) async {
    final api = ref.read(apiProvider);
    final request = {
      ..._basket(),
      'vehicleId': vehicle.id,
      'start': _start,
      'photoIds': [for (final photo in _photos) photo.id],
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
    _price(vehicle);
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
            services: _servicesKey(catalog.requireValue),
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
            onPressed: _start == null
                ? null
                : () {
                    _step = 2;
                    _price(vehicle!);
                  },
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
              builder: (slots) => _times(texts, slots),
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
    final language = Localizations.localeOf(context).languageCode;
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
          for (final service in catalog.services)
            if (service.prices[vehicle.classCode] case final price?)
              BomboChoice(
                selected: _services.contains(service.id),
                onTap: () => _toggle(service, catalog),
                child: Row(
                  spacing: 12,
                  children: [
                    ServiceBadge(service.icon, size: 44),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(service.name.of(language), style: BomboText.h3),
                          Text(
                            '${texts.iqd(price.price)} · '
                            '${texts.minutes(price.durationMin)}',
                          ),
                        ],
                      ),
                    ),
                    if (_services.contains(service.id))
                      const BomboIcon('check', color: BomboColors.deep),
                  ],
                ),
              ),
          if (!catalog.services.any(
            (s) => s.prices.containsKey(vehicle.classCode),
          ))
            Text(texts.priceSoon),
        ],
      ],
    );
  }

  Widget _times(AppTexts texts, Slots slots) {
    if (slots.days.isEmpty) {
      return BomboMessage(mood: BomboMood.sad, title: texts.noTimes, body: '');
    }
    final day = _day.clamp(0, slots.days.length - 1);
    final bold = BomboText.body.copyWith(fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(texts.minutes(slots.durationMin), textAlign: TextAlign.center),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final (i, starts) in slots.days.indexed)
                BomboChoice(
                  selected: i == day,
                  onTap: () => setState(() {
                    _day = i;
                    _start = null;
                  }),
                  child: Text(texts.dayOf(starts.first), style: bold),
                ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final start in slots.days[day])
              BomboChoice(
                selected: start == _start,
                onTap: () => setState(() => _start = start),
                child: Text(clockOf(start), style: bold),
              ),
          ],
        ),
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
            onTap: () {
              _freeWash = !_freeWash;
              _price(vehicle);
            },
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
            onChanged: (id, n) {
              _cart[id] = n;
              _price(vehicle);
            },
          ),
        ],
        FutureBuilder(
          future: _bill,
          builder: (context, result) {
            final settled = result.connectionState == ConnectionState.done;
            return AsyncBody<Bill>(
              switch (result) {
                AsyncSnapshot(:final error?) when settled => AsyncError(
                  error,
                  StackTrace.empty,
                ),
                // The last bill stays while a new one is worked out, but
                // cannot be confirmed.
                AsyncSnapshot(:final data?) => AsyncData(data),
                _ => const AsyncLoading(),
              },
              onRetry: () => _price(vehicle),
              builder: (bill) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  BomboCard(child: BillView(bill)),
                  Text(texts.payAtStation, textAlign: TextAlign.center),
                  if (anyProblem(texts.error) case final text?)
                    BomboProblem(text),
                  BomboButton(
                    label: busy || !settled
                        ? texts.loading
                        : texts.confirmBooking,
                    onPressed: busy || !settled
                        ? null
                        : () => _confirm(vehicle, bill, query),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

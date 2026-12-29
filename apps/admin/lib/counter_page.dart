import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'customers_page.dart';
import 'orders_page.dart';
import 'parts.dart';

enum _Kind { walkIn, booking, sale }

/// Everything that starts at the counter: a car that drove in, a booking made
/// for someone, or products alone.
class CounterPage extends ConsumerStatefulWidget {
  const CounterPage({super.key, this.customerId});
  final String? customerId;
  @override
  ConsumerState<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends ConsumerState<CounterPage> with Submitting {
  _Kind _kind = _Kind.walkIn;
  late String? _customer = widget.customerId;
  String? _car;
  final _services = <String>{};
  final Cart _cart = {};
  bool _freeWash = false;
  int? _start;
  int _attempt = 0;
  final _tendered = TextEditingController();
  final _key = RetryKey();

  @override
  void dispose() {
    _tendered.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _customer = widget.customerId;
    _car = null;
    _services.clear();
    _cart.clear();
    _freeWash = false;
    _start = null;
    _tendered.clear();
  });

  Future<void> _place(Bill bill, String? coupon) async {
    final api = ref.read(apiProvider), navigator = Navigator.of(context);
    final isSection = ModalRoute.of(context)?.isFirst ?? true;
    final sale = _kind == _Kind.sale;
    final values = <String, Object?>{
      'customerId': _customer,
      'products': cartLines(_cart),
      'coupon': coupon,
      'expectedTotal': bill.total,
      if (sale)
        'tendered': numberIn(_tendered)
      else ...{
        'vehicleId': _car,
        'serviceIds': _services.toList(),
        'freeWash': _freeWash,
        if (_kind == _Kind.booking) 'start': _start,
      },
    };
    Order? order;
    final done = await submit(
      () async => order = await api.placeOrder(
        switch (_kind) {
          _Kind.walkIn => 'walk-ins',
          _Kind.booking => 'bookings',
          _Kind.sale => 'sales',
        },
        values,
        _key.of(values),
      ),
    );
    if (!mounted) return;
    changed(ref);
    if (!done) return setState(() => _attempt++);
    final page = MaterialPageRoute<void>(
      builder: (_) => ManagedOrderPage(order!.id),
    );
    if (isSection) {
      _clear();
      navigator.push(page);
    } else {
      navigator.pushReplacement(page);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), customerId = _customer;
    return AdminPage(
      title: texts.navCounter,
      maxWidth: 820,
      children: [
        Choices(
          options: {
            _Kind.walkIn: texts.walkIn,
            _Kind.booking: texts.booking,
            _Kind.sale: texts.productSale,
          },
          value: _kind,
          onChanged: (kind) => setState(() {
            _kind = kind;
            _start = null;
          }),
        ),
        if (customerId != null) ..._chosenCustomer(texts, customerId),
        if (_kind == _Kind.sale) ...[
          if (customerId == null)
            ExpansionTile(
              title: Text(texts.findCustomer),
              subtitle: Text(texts.noName, style: muted),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: _finder(),
                ),
              ],
            ),
          ..._products(texts),
          if (cartLines(_cart).isNotEmpty) _bill(texts, null),
        ] else if (customerId == null)
          _finder(),
      ],
    );
  }

  Widget _finder() =>
      CustomerFinder(onChosen: (id) => setState(() => _customer = id));

  List<Widget> _chosenCustomer(AppTexts texts, String id) {
    final value = ref.watch(customerProvider(id));
    return [
      AsyncBody(
        value,
        onRetry: () => ref.invalidate(customerProvider(id)),
        builder: (customer) {
          final car = customer.vehicles.length == 1
              ? customer.vehicles.single
              : customer.vehicles.where((v) => v.id == _car).firstOrNull;
          // The only car is chosen by itself.
          _car = car?.id;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              BomboCard(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.fullName, style: BomboText.h3),
                        Text(
                          localPhone(customer.phone),
                          textDirection: TextDirection.ltr,
                        ),
                      ],
                    ),
                    if (widget.customerId == null)
                      ActionButton(texts.changeCustomer, onPressed: _clear),
                  ],
                ),
              ),
              if (_kind != _Kind.sale) ...[
                for (final v in customer.vehicles)
                  BomboChoice(
                    selected: v == car,
                    onTap: () => setState(() {
                      _car = v.id;
                      _start = null;
                      _services.clear();
                    }),
                    child: VehicleTile(v),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ActionButton(
                    texts.addCar,
                    icon: 'plus',
                    onPressed: () => open<void>(context, CarPage(id)),
                  ),
                ),
                if (car != null)
                  ..._wash(texts, car, customer.loyalty!.freeWashes),
              ],
            ],
          );
        },
      ),
    ];
  }

  List<Widget> _wash(AppTexts texts, Vehicle car, int freeWashes) {
    final services =
        ref.watch(catalogProvider).value?.services ?? const <WashService>[];
    final hasWash = services.any((s) => s.isWash && _services.contains(s.id));
    final slots = adminSlotsProvider((
      classCode: car.classCode,
      services: servicesKey(_services, services),
    ));
    return [
      Text(texts.chooseServices, style: BomboText.h2),
      ServicePicker(
        services: services,
        classCode: car.classCode,
        chosen: _services,
        onTap: (service) => setState(() {
          _start = null;
          _freeWash = false;
          toggleService(_services, service, services);
        }),
      ),
      if (_services.isNotEmpty) ...[
        if (_kind == _Kind.booking) ...[
          Text(texts.chooseTime, style: BomboText.h2),
          AsyncBody(
            ref.watch(slots),
            onRetry: () => ref.invalidate(slots),
            builder: (free) => TimePicker(
              slots: free,
              value: _start,
              onChanged: (start) => setState(() => _start = start),
            ),
          ),
        ],
        if (freeWashes > 0 && hasWash)
          Toggle(
            texts.freeWash,
            _freeWash,
            (value) => setState(() => _freeWash = value),
          ),
        ..._products(texts),
        if (_kind == _Kind.walkIn || _start != null) _bill(texts, car),
      ],
    ];
  }

  List<Widget> _products(AppTexts texts) {
    final all = ref.watch(productsProvider).value;
    keepSold(_cart, all);
    final products = [
      for (final product in all ?? const <Product>[])
        if (product.stock > 0 || (_cart[product.id] ?? 0) > 0) product,
    ];
    if (products.isEmpty) {
      return [if (_kind == _Kind.sale) Text(texts.shopEmpty)];
    }
    return [
      Text(texts.addProducts, style: BomboText.h2),
      ProductList(
        products: products,
        cart: _cart,
        onChanged: (id, n) => setState(() => _cart[id] = n),
      ),
    ];
  }

  Widget _bill(AppTexts texts, Vehicle? car) => LiveBill(
    basket: {
      'serviceIds': car == null ? const <String>[] : _services.toList(),
      'products': cartLines(_cart),
      'freeWash': car != null && _freeWash,
      'classCode': car?.classCode,
      'customerId': _customer,
      'start': _start,
    },
    attempt: _attempt,
    quote: ref.read(apiProvider).priceFor,
    builder: (bill, coupon, {required settled}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        if (_kind == _Kind.sale)
          TenderField(
            total: bill.total,
            controller: _tendered,
            error: problem('tendered', texts.error),
          ),
        if (anyProblem(texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy || !settled
              ? texts.loading
              : switch (_kind) {
                  _Kind.walkIn => texts.register,
                  _Kind.booking => texts.confirmBooking,
                  _Kind.sale => texts.sellNow,
                },
          onPressed: busy || !settled ? null : () => _place(bill, coupon),
        ),
      ],
    ),
  );
}

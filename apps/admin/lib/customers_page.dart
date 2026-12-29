import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'counter_page.dart';
import 'models.dart';
import 'orders_page.dart';
import 'parts.dart';
import 'scanner.dart';

class CustomersPage extends StatelessWidget {
  const CustomersPage({super.key});
  @override
  Widget build(BuildContext context) => AdminPage(
    title: AppTexts.of(context).navCustomers,
    children: [
      CustomerFinder(onChosen: (id) => open<void>(context, CustomerPage(id))),
    ],
  );
}

/// Search by name, phone, plate or the customer's code, or add someone new.
class CustomerFinder extends ConsumerStatefulWidget {
  const CustomerFinder({super.key, required this.onChosen});
  final ValueChanged<String> onChosen;
  @override
  ConsumerState<CustomerFinder> createState() => _CustomerFinderState();
}

class _CustomerFinderState extends ConsumerState<CustomerFinder>
    with Submitting {
  String _query = '';

  Future<void> _scan() async {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    final code = await open<String>(context, const ScannerPage());
    if (code == null || !mounted) return;
    var found = <Customer>[];
    final done = await submit(() async {
      final page = await api.paged(
        withQuery('/v1/admin/customers', {'q': code}),
        null,
        Customer.listed,
      );
      found = page.items;
    });
    if (!mounted) return;
    if (found.length == 1) return widget.onChosen(found.single.id);
    say(
      context,
      done
          ? texts.customerNotFound
          : anyProblem(texts.error) ?? texts.errorBody,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SearchField(
          texts.findCustomer,
          (query) => setState(() => _query = query),
        ),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ActionButton(
              texts.scanQr,
              icon: 'qr',
              onPressed: busy ? null : _scan,
            ),
            ActionButton(
              texts.newCustomer,
              icon: 'plus',
              onPressed: () =>
                  open<void>(context, CustomerForm(onCreated: widget.onChosen)),
            ),
          ],
        ),
        PagedView(
          customersAt,
          withQuery('customers', {'q': _query.isEmpty ? null : _query}),
          empty: texts.customerNotFound,
          builder: (customer) => BomboChoice(
            selected: false,
            onTap: () => widget.onChosen(customer.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(customer.fullName, style: BomboText.h3),
                Text(
                  localPhone(customer.phone),
                  textDirection: TextDirection.ltr,
                ),
                for (final car in customer.vehicles)
                  Text(carText(car.make, car.model, car.plate), style: muted),
                Text(texts.stampsNow(customer.stamps), style: muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class CustomerForm extends ConsumerStatefulWidget {
  const CustomerForm({super.key, this.customer, this.onCreated});
  final Customer? customer;
  final ValueChanged<String>? onCreated;
  @override
  ConsumerState<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends ConsumerState<CustomerForm> {
  late final _name = TextEditingController(text: widget.customer?.fullName);
  late final _phone = TextEditingController(
    text: switch (widget.customer) {
      final customer? => localPhone(customer.phone),
      _ => null,
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save(Json values) async {
    final api = ref.read(apiProvider);
    if (widget.customer case final customer?) {
      return api.saveCustomer(customer.id, values);
    }
    final id = await api.addCustomer(values);
    // Once this form has closed, so what opens next is not closed instead.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.onCreated?.call(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), customer = widget.customer;
    return EditPage(
      title: customer == null ? texts.newCustomer : texts.editCustomer,
      snapshot: () => {'fullName': _name.text, 'phone': _phone.text},
      onSave: _save,
      fields: (problem) => [
        BomboField(
          label: texts.fullName,
          controller: _name,
          error: problem('fullName'),
        ),
        BomboField(
          label: texts.phone,
          controller: _phone,
          error: problem('phone'),
          keyboardType: TextInputType.phone,
          leftToRight: true,
          hint: customer?.hasAccount ?? false ? texts.phoneChangeNote : null,
        ),
      ],
    );
  }
}

/// Adds a car to a customer, or edits one.
class CarPage extends ConsumerWidget {
  const CarPage(this.customer, {super.key, this.vehicle});
  final String customer;
  final Vehicle? vehicle;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    return AdminPage(
      title: vehicle == null ? texts.addCar : texts.editCar,
      maxWidth: 720,
      children: [
        VehicleEditor(
          vehicle: vehicle,
          onSave: (values) => vehicle == null
              ? api.addCar(customer, values)
              : api.saveCar(customer, vehicle!.id, values),
          onRemove: () => api.removeCar(customer, vehicle!.id),
          onDone: () {
            changed(ref);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

class CustomerPage extends ConsumerWidget {
  const CustomerPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final value = ref.watch(customerProvider(id));
    return AdminPage(
      title: value.value?.fullName ?? texts.loading,
      children: [
        AsyncBody(
          value,
          onRetry: () => ref.invalidate(customerProvider(id)),
          builder: (customer) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              BomboCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(customer.fullName, style: BomboText.h2),
                    Text(
                      localPhone(customer.phone),
                      textDirection: TextDirection.ltr,
                    ),
                    if (!customer.hasAccount) Tag(texts.noAccount),
                  ],
                ),
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ActionButton(
                    texts.navCounter,
                    icon: 'plus',
                    main: true,
                    onPressed: () =>
                        open<void>(context, CounterPage(customerId: id)),
                  ),
                  ActionButton(
                    texts.edit,
                    icon: 'edit',
                    onPressed: () =>
                        open<void>(context, CustomerForm(customer: customer)),
                  ),
                ],
              ),
              Text(texts.customerCars, style: BomboText.h2),
              CardGrid(
                children: [
                  for (final car in customer.vehicles)
                    BomboChoice(
                      selected: false,
                      onTap: () =>
                          open<void>(context, CarPage(id, vehicle: car)),
                      child: VehicleTile(car),
                    ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionButton(
                  texts.addCar,
                  icon: 'plus',
                  onPressed: () => open<void>(context, CarPage(id)),
                ),
              ),
              Text(texts.tabLoyalty, style: BomboText.h2),
              _LoyaltyCard(customer),
              Text(texts.recentOrders, style: BomboText.h2),
              if (customer.orders.isEmpty) Text(texts.nothingFound),
              CardGrid(
                children: [
                  for (final order in customer.orders)
                    OrderCard(
                      order,
                      onTap: () =>
                          open<void>(context, ManagedOrderPage(order.id)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoyaltyCard extends StatelessWidget {
  const _LoyaltyCard(this.customer);
  final Customer customer;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), loyalty = customer.loyalty!;
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(texts.stampsNow(loyalty.stamps), style: BomboText.h3),
          if (loyalty.freeWashes > 0) Tag(texts.freeWash, good: true),
          for (final entry in loyalty.history)
            Text(
              [
                '${entry.delta > 0 ? '+' : ''}${entry.delta}',
                dateOf(entry.at),
                ?switch (entry.kind) {
                  'redeem' => texts.entryRedeem,
                  'correction' => texts.entryCorrection,
                  _ => entry.vehicle,
                },
                ?entry.reason,
              ].join(' · '),
              style: muted,
            ),
          ActionButton(
            texts.correctStamps,
            icon: 'edit',
            onPressed: () => open<void>(context, _StampsForm(customer.id)),
          ),
        ],
      ),
    );
  }
}

class _StampsForm extends ConsumerStatefulWidget {
  const _StampsForm(this.customer);
  final String customer;
  @override
  ConsumerState<_StampsForm> createState() => _StampsFormState();
}

class _StampsFormState extends ConsumerState<_StampsForm> {
  final _delta = TextEditingController(), _reason = TextEditingController();
  final _key = RetryKey();

  @override
  void dispose() {
    _delta.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return EditPage(
      title: texts.correctStamps,
      snapshot: () => {'delta': numberIn(_delta), 'reason': _reason.text},
      onSave: (values) => ref
          .read(apiProvider)
          .correctStamps(widget.customer, values, _key.of(values)),
      fields: (problem) => [
        NumberField(texts.stampsToAdd, _delta, error: problem('delta')),
        BomboField(
          label: texts.reason,
          controller: _reason,
          error: problem('reason'),
        ),
      ],
    );
  }
}

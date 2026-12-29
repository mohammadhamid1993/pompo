import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'customers_page.dart';
import 'parts.dart';

class LanePage extends ConsumerWidget {
  const LanePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.navLane,
      children: [
        AsyncBody(
          ref.watch(laneProvider),
          onRetry: () => ref.invalidate(laneProvider),
          builder: (orders) {
            final days = <String, List<Order>>{};
            for (final order in orders) {
              final wash = order.wash!;
              final title = wash.status == WashStatus.washing
                  ? texts.statusWashing
                  : dateOf(wash.start) == dateOf(nowSeconds)
                  ? texts.today
                  : texts.dayOf(wash.start);
              (days[title] ??= []).add(order);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (orders.isEmpty)
                  BomboMessage(
                    mood: BomboMood.happy,
                    title: texts.laneEmpty,
                    body: '',
                  ),
                for (final MapEntry(:key, :value) in days.entries) ...[
                  Text(key, style: BomboText.h2),
                  CardGrid(
                    children: [for (final order in value) _LaneCard(order)],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _LaneCard extends StatelessWidget {
  const _LaneCard(this.order);
  final Order order;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      BomboChoice(
        selected: order.wash!.status == WashStatus.washing,
        onTap: () => open<void>(context, ManagedOrderPage(order.id)),
        child: WashSummary(order),
      ),
      OrderActions(order),
    ],
  );
}

/// Who, which car, when and what.
class WashSummary extends StatelessWidget {
  const WashSummary(this.order, {super.key});
  final Order order;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), wash = order.wash;
    final language = Localizations.localeOf(context).languageCode;
    final at = wash?.start ?? order.createdAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(titleOf(order, texts), style: BomboText.h3),
            Tag(
              lookOf(order, texts).$2,
              warns: order.status == OrderStatus.cancelled,
            ),
            // Products alone are paid when handed over, and say so already.
            if (wash != null && order.status == OrderStatus.paid)
              Tag(texts.paidOrders, good: true),
            if (order.status == OrderStatus.open &&
                wash?.status == WashStatus.completed)
              Tag(texts.dueOrders, warns: true),
            if (wash?.arrivedAt case final arrived? when wash!.isLive)
              Tag(texts.arrivedAt(clockOf(arrived)), good: true),
          ],
        ),
        Text('${texts.dayOf(at)} · ${clockOf(at)}', style: BomboText.h3),
        Text(order.customer?.fullName ?? texts.noName),
        if (wash != null) Text(carText(wash.make, wash.model, wash.plate)),
        Text(
          order.bill.lines
              .map(
                (l) =>
                    l.name.of(language) +
                    (l.quantity > 1 ? ' × ${l.quantity}' : ''),
              )
              .join('، '),
          style: muted,
        ),
        Text(texts.iqd(order.bill.total), style: BomboText.h3),
      ],
    );
  }
}

/// What can be done with an order now, and nothing else.
class OrderActions extends ConsumerWidget {
  const OrderActions(this.order, {super.key});
  final Order order;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    final wash = order.wash;
    Doing move(String label, String step, {String? icon, bool main = false}) =>
        Doing(
          label,
          () => api.moveWash(order.id, step),
          // A row of buttons changes with the wash; each keeps its own state.
          key: ValueKey(step),
          icon: icon,
          main: main,
        );
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (wash?.status == WashStatus.waiting) ...[
          if (wash!.arrivedAt == null)
            move(texts.arrived, 'arrive', icon: 'pin'),
          move(texts.startWash, 'start', icon: 'drop', main: true),
        ],
        if (wash?.status == WashStatus.washing) ...[
          move(texts.completeWash, 'complete', icon: 'check', main: true),
          move(texts.undoStart, 'undo-start'),
        ],
        if (order.status == OrderStatus.open &&
            (wash == null || wash.status == WashStatus.completed))
          ActionButton(
            texts.takeCash,
            icon: 'cash',
            main: true,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PayDialog(order),
            ),
          ),
        if (order.canCancel)
          Doing(
            wash == null ? texts.cancelOrder : texts.cancelBooking,
            () => api.cancelManaged(order.id),
            key: const ValueKey('cancel'),
            danger: true,
            ask: texts.cancelAsk,
          ),
        if (order.invoice case final invoice?)
          ActionButton(
            texts.sendInvoice,
            icon: 'share',
            onPressed: () => shareInvoice(
              context,
              invoice,
              phone: invoice.customerPhone ?? '',
            ),
          ),
      ],
    );
  }
}

/// How much was handed over, and what to give back.
class TenderField extends StatelessWidget {
  const TenderField({
    super.key,
    required this.total,
    required this.controller,
    this.error,
  });
  final int total;
  final TextEditingController controller;
  final String? error;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final change = (numberIn(controller) ?? 0) - total;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            NumberField(texts.tendered, controller, error: error),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionButton(
                  texts.exactAmount,
                  onPressed: () => controller.text = '$total',
                ),
                // The next whole count of each big note.
                for (final amount in {
                  for (final note in const [25000, 50000])
                    (total / note).ceil() * note,
                })
                  if (amount > total)
                    ActionButton(
                      texts.iqd(amount),
                      onPressed: () => controller.text = '$amount',
                    ),
              ],
            ),
            if (change > 0)
              Text(
                texts.changeDue(texts.iqd(change)),
                style: BomboText.h2.copyWith(color: BomboColors.mintDark),
              ),
          ],
        );
      },
    );
  }
}

class PayDialog extends ConsumerStatefulWidget {
  const PayDialog(this.order, {super.key});
  final Order order;
  @override
  ConsumerState<PayDialog> createState() => _PayDialogState();
}

class _PayDialogState extends ConsumerState<PayDialog> with Submitting {
  final _tendered = TextEditingController();

  @override
  void dispose() {
    _tendered.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final api = ref.read(apiProvider), id = widget.order.id;
    final done = await submit(() => api.takeCash(id, numberIn(_tendered) ?? 0));
    if (!mounted) return;
    changed(ref);
    if (!done) return;
    final navigator = Navigator.of(context)..pop();
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => ManagedOrderPage(id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), total = widget.order.bill.total;
    return AlertDialog(
      title: Text(
        '${titleOf(widget.order, texts)} · ${texts.iqd(total)}',
        style: BomboText.h2,
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              TenderField(
                total: total,
                controller: _tendered,
                error: problem('tendered', texts.error),
              ),
              if (problem(null, texts.error) case final text?)
                BomboProblem(text),
            ],
          ),
        ),
      ),
      actions: [
        ActionButton(
          texts.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ListenableBuilder(
          listenable: _tendered,
          builder: (context, _) => ActionButton(
            texts.takeCash,
            main: true,
            onPressed: busy || (numberIn(_tendered) ?? -1) < total
                ? null
                : _pay,
          ),
        ),
      ],
    );
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String _view = 'due', _query = '';
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.navOrders,
      children: [
        SearchField(
          texts.findOrder,
          (query) => setState(() {
            _query = query;
            // A number is looked for everywhere.
            if (query.isNotEmpty) _view = 'all';
          }),
        ),
        Choices(
          options: {
            'due': texts.dueOrders,
            'paid': texts.paidOrders,
            'cancelled': texts.cancelledOrders,
            'all': texts.allOrders,
          },
          value: _view,
          onChanged: (view) => setState(() => _view = view),
        ),
        PagedView(
          ordersAt,
          withQuery('orders', {
            'view': _view,
            'q': _query.isEmpty ? null : _query,
          }),
          empty: texts.nothingFound,
          builder: (order) => BomboChoice(
            selected: false,
            onTap: () => open<void>(context, ManagedOrderPage(order.id)),
            child: WashSummary(order),
          ),
        ),
      ],
    );
  }
}

class ManagedOrderPage extends ConsumerWidget {
  const ManagedOrderPage(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final value = ref.watch(managedOrderProvider(id));
    final order = value.value;
    return AdminPage(
      title: order == null ? texts.loading : titleOf(order, texts),
      maxWidth: 720,
      children: [
        AsyncBody(
          value,
          onRetry: () => ref.invalidate(managedOrderProvider(id)),
          builder: (order) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              BomboCard(child: WashSummary(order)),
              OrderActions(order),
              if (order.customer case final customer?)
                BomboChoice(
                  selected: false,
                  onTap: () => open<void>(context, CustomerPage(customer.id)),
                  child: Row(
                    spacing: 12,
                    children: [
                      const BomboIcon('user', color: BomboColors.deep),
                      Expanded(child: Text(customer.fullName)),
                      Text(
                        localPhone(customer.phone),
                        textDirection: TextDirection.ltr,
                      ),
                    ],
                  ),
                ),
              if (order.wash case final wash? when wash.photoIds.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final photo in wash.photoIds)
                      MediaPicture(photo, size: 160, icon: 'camera'),
                  ],
                ),
              if (order.invoice case final invoice?) ...[
                Text(texts.invoiceNumber(invoice.number), style: BomboText.h2),
                InvoiceCard(invoice),
              ] else
                BomboCard(child: BillView(order.bill)),
              if (order.wash case Wash(:final stars?, :final comment))
                BomboCard(
                  child: Text(
                    '${texts.starsCount(stars)}'
                    '${comment == null ? '' : '\n$comment'}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

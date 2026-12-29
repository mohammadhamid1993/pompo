import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_screen.dart';
import 'form_page.dart';
import 'order_screen.dart';

/// Bookings and product orders together, newest first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    return FormPage(
      isTab: true,
      mood: BomboMood.soapy,
      title: texts.tabOrders,
      onRefresh: signedIn ? () => ref.refresh(ordersProvider.future) : null,
      children: [
        if (!signedIn)
          const SignInPrompt()
        else
          AsyncBody(
            ref.watch(ordersProvider),
            onRetry: () => ref.invalidate(ordersProvider),
            builder: (list) => list.items.isEmpty
                ? BomboMessage(
                    mood: BomboMood.look,
                    title: texts.noOrders,
                    body: texts.noOrdersBody,
                    actionLabel: texts.bookWash,
                    onAction: () => openBooking(context, ref),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final order in list.items)
                        OrderCard(
                          order,
                          onTap: () => openOrder(context, order.id),
                        ),
                      if (list.nextCursor != null) const _More(),
                    ],
                  ),
          ),
      ],
    );
  }
}

class _More extends ConsumerStatefulWidget {
  const _More();
  @override
  ConsumerState<_More> createState() => _MoreState();
}

class _MoreState extends ConsumerState<_More> with Submitting {
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return TextButton(
      onPressed: busy
          ? null
          : () => submit(ref.read(ordersProvider.notifier).more),
      child: Text(
        busy ? texts.loading : problem(null, texts.error) ?? texts.showMore,
      ),
    );
  }
}

(BomboMood, String) lookOf(Order order, AppTexts texts) =>
    switch ((order.wash?.status, order.status)) {
      (WashStatus.waiting, _) => (BomboMood.dirty, texts.statusWaiting),
      (WashStatus.washing, _) => (BomboMood.soapy, texts.statusWashing),
      (WashStatus.completed, _) => (BomboMood.shiny, texts.statusCompleted),
      (WashStatus.cancelled, _) ||
      (_, OrderStatus.cancelled) => (BomboMood.sad, texts.statusCancelled),
      (_, OrderStatus.open) => (BomboMood.happy, texts.statusHeld),
      (_, OrderStatus.paid) => (BomboMood.shiny, texts.statusCollected),
    };

String titleOf(Order order, AppTexts texts) => switch (order.wash) {
  null => texts.orderNumber(order.number),
  final wash when wash.isWalkIn => texts.walkInNumber(wash.number),
  final wash => texts.bookingNumber(wash.number),
};

class OrderCard extends StatelessWidget {
  const OrderCard(this.order, {super.key, required this.onTap});
  final Order order;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final (mood, status) = lookOf(order, texts);
    final at = order.wash?.start ?? order.createdAt;
    final muted = BomboText.small.copyWith(color: BomboColors.inkSoft);
    return BomboChoice(
      selected: false,
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          Bombo(mood, size: 64),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titleOf(order, texts), style: BomboText.h3),
                Text(
                  order.bill.lines.map((l) => l.name.of(language)).join('، '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('${texts.dayOf(at)} · ${clockOf(at)}', style: muted),
                Text(
                  status,
                  style: BomboText.small.copyWith(
                    color: BomboColors.deep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

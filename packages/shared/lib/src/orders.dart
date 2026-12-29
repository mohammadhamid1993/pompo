import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The lines and sums of a bill, as the API worked them out.
class BillView extends StatelessWidget {
  const BillView(this.bill, {super.key});
  final Bill bill;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    // The amount drops below its label when the two do not fit side by side.
    Widget row(String label, String amount, {TextStyle? style}) => SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label, style: style),
          Text(amount, style: style),
        ],
      ),
    );
    final saving = BomboText.body.copyWith(color: BomboColors.mintDark);
    return Column(
      spacing: 6,
      children: [
        for (final line in bill.lines)
          row(
            line.quantity == 1
                ? line.name.of(language)
                : '${line.name.of(language)} × ${line.quantity}',
            texts.iqd(line.unitPrice * line.quantity),
          ),
        if (bill.total != bill.subtotal) ...[
          const Divider(color: BomboColors.line),
          row(texts.subtotal, texts.iqd(bill.subtotal)),
        ],
        if (bill.discount > 0)
          row(
            bill.promotion?.name.of(language) ?? texts.discount,
            '− ${texts.iqd(bill.discount)}',
            style: saving,
          ),
        if (bill.freeWashValue > 0)
          row(
            texts.freeWash,
            '− ${texts.iqd(bill.freeWashValue)}',
            style: saving,
          ),
        const Divider(color: BomboColors.line),
        row(texts.total, texts.iqd(bill.total), style: BomboText.h3),
      ],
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
  const OrderCard(
    this.order, {
    super.key,
    required this.onTap,
    this.showCustomer = false,
  });
  final Order order;
  final VoidCallback onTap;
  final bool showCustomer;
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
                if (showCustomer)
                  Text(order.customer?.fullName ?? texts.noName),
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

/// "10% off · Friday · from 20,000 IQD", with only what applies.
String offerSummary(
  AppTexts texts, {
  required bool isPercent,
  required int value,
  required int? weekday,
  required int minTotal,
  required int? endsAt,
}) => [
  texts.offerOff(isPercent ? '$value%' : texts.iqd(value)),
  if (weekday != null) texts.dayName(weekday),
  if (minTotal > 0) texts.offerMinimum(texts.iqd(minTotal)),
  // The end is the first moment without the offer.
  if (endsAt != null) texts.offerUntil(texts.dayOf(endsAt - 1)),
].join(' · ');

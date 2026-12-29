import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'basics.dart';
import 'orders.dart';

/// The invoice as a WhatsApp message, in the language of the app.
String invoiceMessage(Invoice invoice, AppTexts texts, String language) {
  final bill = invoice.bill;
  return [
    '*${texts.appName} — ${texts.invoiceNumber(invoice.number)}*',
    '${dateOf(invoice.paidAt)} ${clockOf(invoice.paidAt)}',
    ?invoice.customerName,
    ?invoice.vehicle,
    '',
    for (final line in bill.lines)
      '• ${line.name.of(language)}${line.quantity > 1 ? ' × ${line.quantity}' : ''}: '
          '${texts.iqd(line.unitPrice * line.quantity)}',
    '',
    if (bill.total != bill.subtotal)
      '${texts.subtotal}: ${texts.iqd(bill.subtotal)}',
    if (bill.discount > 0)
      '${bill.promotion?.name.of(language) ?? texts.discount}: -${texts.iqd(bill.discount)}',
    if (bill.freeWashValue > 0)
      '${texts.freeWash}: -${texts.iqd(bill.freeWashValue)}',
    '*${texts.total}: ${texts.iqd(bill.total)}*',
    texts.paidCash,
  ].join('\n');
}

/// Opens WhatsApp with [text] written, to [phone] or to a chat chosen there.
Future<void> openWhatsApp(
  BuildContext context,
  String text, {
  String phone = '',
}) async {
  final failed = AppTexts.of(context).cannotOpen;
  final opened = await launchUrl(
    Uri.parse(
      'https://wa.me/${phone.replaceFirst('+', '')}'
      '?text=${Uri.encodeComponent(text)}',
    ),
    mode: LaunchMode.externalApplication,
  );
  if (!opened && context.mounted) say(context, failed);
}

Future<void> shareInvoice(
  BuildContext context,
  Invoice invoice, {
  String phone = '',
}) => openWhatsApp(
  context,
  invoiceMessage(
    invoice,
    AppTexts.of(context),
    Localizations.localeOf(context).languageCode,
  ),
  phone: phone,
);

/// +9647701234567 as people here write it.
String localPhone(String phone) => phone.replaceFirst('+964', '0');

class InvoiceCard extends StatelessWidget {
  const InvoiceCard(this.invoice, {super.key});
  final Invoice invoice;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${dateOf(invoice.paidAt)} · ${clockOf(invoice.paidAt)}'),
          if (invoice.customerName case final name?)
            Text(name, style: BomboText.h3),
          if (invoice.customerPhone case final phone?)
            Text(localPhone(phone), textDirection: TextDirection.ltr),
          if (invoice.vehicle case final vehicle?) Text(vehicle),
          const SizedBox(height: 12),
          BillView(invoice.bill),
          const SizedBox(height: 8),
          Text(
            texts.paidCash,
            style: BomboText.h3.copyWith(color: BomboColors.mintDark),
          ),
        ],
      ),
    );
  }
}

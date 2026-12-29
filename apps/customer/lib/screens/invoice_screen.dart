import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'form_page.dart';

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
    if (bill.discount > 0) '${texts.discount}: -${texts.iqd(bill.discount)}',
    if (bill.freeWashValue > 0)
      '${texts.freeWash}: -${texts.iqd(bill.freeWashValue)}',
    '*${texts.total}: ${texts.iqd(bill.total)}*',
    texts.paidCash,
  ].join('\n');
}

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen(this.invoice, {super.key});
  final Invoice invoice;

  Future<void> _share(BuildContext context) async {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final text = Uri.encodeComponent(invoiceMessage(invoice, texts, language));
    final opened = await launchUrl(
      Uri.parse('https://wa.me/?text=$text'),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) say(context, texts.cannotOpen);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.shiny,
      title: texts.invoiceNumber(invoice.number),
      children: [
        BomboCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${dateOf(invoice.paidAt)} · ${clockOf(invoice.paidAt)}'),
              if (invoice.customerName case final name?)
                Text(name, style: BomboText.h3),
              if (invoice.customerPhone case final phone?)
                Text(
                  phone.replaceFirst('+964', '0'),
                  textDirection: TextDirection.ltr,
                ),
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
        ),
        BomboButton(
          label: texts.shareWhatsApp,
          icon: 'share',
          onPressed: () => _share(context),
        ),
      ],
    );
  }
}

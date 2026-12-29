import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen(this.invoice, {super.key});
  final Invoice invoice;

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.shiny,
      title: texts.invoiceNumber(invoice.number),
      children: [
        InvoiceCard(invoice),
        BomboButton(
          label: texts.shareWhatsApp,
          icon: 'share',
          onPressed: () => shareInvoice(context, invoice),
        ),
      ],
    );
  }
}

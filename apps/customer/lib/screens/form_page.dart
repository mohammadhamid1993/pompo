import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The frame every account page shares.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.mood,
    required this.title,
    required this.children,
  });
  final BomboMood mood;
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      child: Column(
        children: [
          BomboPageHeader(
            mood: mood,
            title: title,
            backLabel: AppTexts.of(context).back,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: children,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller, this.error});
  final TextEditingController controller;
  final String? error;
  @override
  Widget build(BuildContext context) => BomboField(
    label: AppTexts.of(context).phone,
    controller: controller,
    keyboardType: TextInputType.phone,
    autofillHints: const [
      AutofillHints.username,
      AutofillHints.telephoneNumber,
    ],
    leftToRight: true,
    error: error,
  );
}

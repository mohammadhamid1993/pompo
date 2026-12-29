import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'sign_in_screen.dart';

/// The frame most pages share. A tab has no way back, and [bottom] stays in sight.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.mood,
    required this.title,
    required this.children,
    this.isTab = false,
    this.onRefresh,
    this.bottom,
  });
  final bool isTab;
  final Future<void> Function()? onRefresh;
  final Widget? bottom;
  final BomboMood mood;
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final page = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          BomboPageHeader(
            mood: mood,
            title: title,
            backLabel: isTab ? null : AppTexts.of(context).back,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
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
    );
    return Scaffold(
      body: onRefresh == null
          ? page
          : RefreshIndicator(onRefresh: onRefresh!, child: page),
      bottomNavigationBar: bottom == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: bottom,
                  ),
                ),
              ),
            ),
    );
  }
}

/// Opens the sign-in page if needed. True once someone is signed in.
Future<bool> ensureSignedIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(sessionProvider).value != null) return true;
  final done = await Navigator.of(context)
      .push(MaterialPageRoute<bool>(builder: (_) => const SignInScreen()));
  return done ?? false;
}

/// What a tab shows to someone who is not signed in.
class SignInPrompt extends ConsumerWidget {
  const SignInPrompt({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return BomboMessage(
      mood: BomboMood.wink,
      title: texts.signInFirst,
      body: texts.signInFirstBody,
      actionLabel: texts.signIn,
      onAction: () => ensureSignedIn(context, ref),
    );
  }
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

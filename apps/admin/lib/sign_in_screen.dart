import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'language_menu.dart';

/// There is no registration and no recovery here: the manager's account is set
/// with a command (docs/SETUP.md).
class AdminSignInScreen extends ConsumerStatefulWidget {
  const AdminSignInScreen({super.key});
  @override
  ConsumerState<AdminSignInScreen> createState() => _AdminSignInScreenState();
}

class _AdminSignInScreenState extends ConsumerState<AdminSignInScreen>
    with Submitting {
  final _phone = TextEditingController(), _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final session = ref.read(sessionProvider.notifier);
    await submit(
      () => session.adminLogin(phone: _phone.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Scaffold(
      backgroundColor: BomboColors.ink,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                spacing: 16,
                children: [
                  const LanguageMenu(),
                  BomboCard(
                    padding: const EdgeInsets.all(24),
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: [
                          const Center(child: Bombo(BomboMood.happy)),
                          Text(
                            texts.adminTitle,
                            style: BomboText.h1,
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            texts.adminSignInBody,
                            textAlign: TextAlign.center,
                          ),
                          BomboField(
                            label: texts.phone,
                            controller: _phone,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [AutofillHints.username],
                            leftToRight: true,
                            error: problem('phone', texts.error),
                          ),
                          BomboPasswordField(
                            label: texts.password,
                            controller: _password,
                            showLabel: texts.showPassword,
                            hideLabel: texts.hidePassword,
                            onSubmitted: _signIn,
                          ),
                          if (problem(null, texts.error) case final text?)
                            BomboProblem(text),
                          BomboButton(
                            label: busy ? texts.loading : texts.signIn,
                            onPressed: busy ? null : _signIn,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

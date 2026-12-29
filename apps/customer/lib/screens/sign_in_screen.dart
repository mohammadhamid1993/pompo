import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'recover_screen.dart';
import 'register_screen.dart';

/// Closes with true once someone is signed in, by whichever way.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> with Submitting {
  final _phone = TextEditingController(), _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final session = ref.read(sessionProvider.notifier);
    final done = await submit(
      () => session.login(phone: _phone.text, password: _password.text),
    );
    if (!done || !mounted) return;
    TextInput.finishAutofillContext();
    Navigator.of(context).pop(true);
  }

  Future<void> _open(Widget page) async {
    final navigator = Navigator.of(context);
    final signedIn = await navigator.push(
      MaterialPageRoute<bool>(builder: (_) => page),
    );
    if (signedIn == true && mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.wink,
      title: texts.signInTitle,
      children: [
        PhoneField(controller: _phone, error: problem('phone', texts.error)),
        BomboPasswordField(
          label: texts.password,
          controller: _password,
          showLabel: texts.showPassword,
          hideLabel: texts.hidePassword,
          onSubmitted: _signIn,
        ),
        if (problem(null, texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy ? texts.loading : texts.signIn,
          onPressed: busy ? null : _signIn,
        ),
        TextButton(
          onPressed: () => _open(RecoverScreen(phone: _phone.text)),
          child: Text(texts.forgotPassword),
        ),
        TextButton(
          onPressed: () => _open(const RegisterScreen()),
          child: Text(texts.createAccount),
        ),
      ],
    );
  }
}

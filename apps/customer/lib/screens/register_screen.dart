import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';

/// Opened from the sign-in page. Closes with true once the account exists.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with Submitting {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final session = ref.read(sessionProvider.notifier);
    final done = await submit(
      () => session.register(
        fullName: _name.text,
        phone: _phone.text,
        password: _password.text,
      ),
    );
    if (!done || !mounted) return;
    TextInput.finishAutofillContext();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.happy,
      title: texts.registerTitle,
      children: [
        BomboField(
          label: texts.fullName,
          controller: _name,
          keyboardType: TextInputType.name,
          autofillHints: const [AutofillHints.name],
          error: problem('fullName', texts.error),
        ),
        PhoneField(controller: _phone, error: problem('phone', texts.error)),
        BomboPasswordField(
          label: texts.password,
          controller: _password,
          showLabel: texts.showPassword,
          hideLabel: texts.hidePassword,
          isNew: true,
          hint: texts.passwordHint,
          error: problem('password', texts.error),
          onSubmitted: _register,
        ),
        if (problem(null, texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy ? texts.loading : texts.createAccount,
          onPressed: busy ? null : _register,
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.haveAccount),
        ),
      ],
    );
  }
}

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';

/// First asks the station for a code, then takes the code and a new password.
/// The code arrives minutes later, so the second step opens on its own too.
class RecoverScreen extends ConsumerStatefulWidget {
  const RecoverScreen({super.key, this.phone = ''});
  final String phone;
  @override
  ConsumerState<RecoverScreen> createState() => _RecoverScreenState();
}

class _RecoverScreenState extends ConsumerState<RecoverScreen> with Submitting {
  late final _phone = TextEditingController(text: widget.phone);
  final _code = TextEditingController(), _password = TextEditingController();
  bool _hasCode = false, _requested = false;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final api = ref.read(apiProvider);
    if (await submit(() => api.requestPasswordReset(_phone.text))) {
      setState(() => _hasCode = _requested = true);
    }
  }

  Future<void> _confirm() async {
    final session = ref.read(sessionProvider.notifier);
    final done = await submit(
      () => session.confirmPasswordReset(
        phone: _phone.text,
        code: _code.text,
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
      mood: BomboMood.look,
      title: texts.recoverTitle,
      children: [
        Text(
          _requested ? texts.codeRequested : texts.recoverBody,
          textAlign: TextAlign.center,
        ),
        PhoneField(controller: _phone, error: problem('phone', texts.error)),
        if (_hasCode) ...[
          BomboField(
            label: texts.code,
            controller: _code,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            leftToRight: true,
            error: problem('code', texts.error),
          ),
          BomboPasswordField(
            label: texts.newPassword,
            controller: _password,
            showLabel: texts.showPassword,
            hideLabel: texts.hidePassword,
            isNew: true,
            hint: texts.passwordHint,
            error: problem('password', texts.error),
            onSubmitted: _confirm,
          ),
        ],
        if (problem(null, texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy
              ? texts.loading
              : _hasCode
              ? texts.setPassword
              : texts.requestCode,
          onPressed: busy
              ? null
              : _hasCode
              ? _confirm
              : _request,
        ),
        TextButton(
          onPressed: busy ? null : () => setState(() => _hasCode = !_hasCode),
          child: Text(_hasCode ? texts.requestCode : texts.haveCode),
        ),
      ],
    );
  }
}

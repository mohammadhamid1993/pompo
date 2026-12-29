import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'sign_in_screen.dart';

void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final account = ref.watch(sessionProvider).value;
    final navigator = Navigator.of(context);
    if (account == null) {
      // The server ended the session while this page was open.
      return FormPage(
        mood: BomboMood.sad,
        title: texts.account,
        children: [
          Text(texts.errorSignedOut, textAlign: TextAlign.center),
          BomboButton(
            label: texts.signIn,
            onPressed: () => navigator.pushReplacement(
              MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
            ),
          ),
        ],
      );
    }
    return FormPage(
      mood: BomboMood.shiny,
      title: texts.account,
      children: [
        _NameCard(account),
        BomboCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texts.phone, style: BomboText.small),
              Text(
                account.localPhone,
                style: BomboText.h3,
                textDirection: TextDirection.ltr,
              ),
              Text(
                texts.phoneFixed,
                style: BomboText.small.copyWith(color: BomboColors.inkSoft),
              ),
            ],
          ),
        ),
        BomboButton(
          label: texts.changePassword,
          icon: 'lock',
          onPressed: () => navigator.push(
            MaterialPageRoute<void>(builder: (_) => const PasswordScreen()),
          ),
        ),
        TextButton(
          onPressed: () {
            navigator.pop();
            ref.read(sessionProvider.notifier).logout();
          },
          child: Text(
            texts.signOut,
            style: const TextStyle(color: BomboColors.bomboDark),
          ),
        ),
      ],
    );
  }
}

class _NameCard extends ConsumerStatefulWidget {
  const _NameCard(this.account);
  final Account account;
  @override
  ConsumerState<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends ConsumerState<_NameCard> with Submitting {
  final _name = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final session = ref.read(sessionProvider.notifier);
    if (!await submit(() => session.rename(_name.text)) || !mounted) return;
    setState(() => _editing = false);
    _say(context, AppTexts.of(context).nameSaved);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    if (!_editing) {
      return BomboCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(texts.fullName, style: BomboText.small),
                  Text(widget.account.fullName, style: BomboText.h3),
                ],
              ),
            ),
            BomboRoundButton(
              icon: 'edit',
              tooltip: texts.editName,
              onPressed: () => setState(() {
                _name.text = widget.account.fullName;
                _editing = true;
              }),
            ),
          ],
        ),
      );
    }
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          BomboField(
            label: texts.fullName,
            controller: _name,
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.name],
            error: problem('fullName', texts.error),
            onSubmitted: _save,
          ),
          if (problem(null, texts.error) case final text?) BomboProblem(text),
          BomboButton(
            label: busy ? texts.loading : texts.save,
            onPressed: busy ? null : _save,
          ),
          TextButton(
            onPressed: busy ? null : () => setState(() => _editing = false),
            child: Text(texts.cancel),
          ),
        ],
      ),
    );
  }
}

class PasswordScreen extends ConsumerStatefulWidget {
  const PasswordScreen({super.key});
  @override
  ConsumerState<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends ConsumerState<PasswordScreen>
    with Submitting {
  final _current = TextEditingController(), _new = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final session = ref.read(sessionProvider.notifier);
    final done = await submit(
      () => session.changePassword(current: _current.text, password: _new.text),
    );
    if (!done || !mounted) return;
    TextInput.finishAutofillContext();
    _say(context, AppTexts.of(context).passwordChanged);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.look,
      title: texts.changePassword,
      children: [
        BomboPasswordField(
          label: texts.currentPassword,
          controller: _current,
          showLabel: texts.showPassword,
          hideLabel: texts.hidePassword,
        ),
        BomboPasswordField(
          label: texts.newPassword,
          controller: _new,
          showLabel: texts.showPassword,
          hideLabel: texts.hidePassword,
          isNew: true,
          hint: texts.passwordHint,
          error: problem('password', texts.error),
          onSubmitted: _save,
        ),
        if (problem(null, texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy ? texts.loading : texts.save,
          onPressed: busy ? null : _save,
        ),
      ],
    );
  }
}

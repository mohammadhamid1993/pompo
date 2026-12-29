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

/// Loading, failed with a way to try again, or the data.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody(
    this.value, {
    super.key,
    required this.onRetry,
    required this.builder,
  });
  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    // Data already on screen stays there when a refresh fails.
    if (value.hasValue) return builder(value.requireValue);
    if (value.error case final error?) {
      final failure = error is ApiException ? error : null;
      final offline = failure?.isOffline ?? false;
      return BomboMessage(
        mood: BomboMood.sad,
        title: offline ? texts.offlineTitle : texts.errorTitle,
        body: texts.error(failure?.code ?? '', field: failure?.field),
        actionLabel: texts.retry,
        onAction: onRetry,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: texts.loading),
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

/// A picture of the shop, or a bubble while there is none.
class MediaPicture extends ConsumerWidget {
  const MediaPicture(this.id, {super.key, required this.size, this.icon});
  final String? id;
  final double size;
  final String? icon;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final api = ref.watch(apiProvider);
    final placeholder = Container(
      width: size,
      height: size,
      color: BomboColors.sky,
      alignment: Alignment.center,
      child: BomboIcon(
        icon ?? 'shop',
        size: size * .45,
        color: BomboColors.deep,
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: id == null
          ? placeholder
          : Image.network(
              api.mediaUrl(id!),
              headers: api.mediaHeaders,
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// The lines and sums of a bill, as the API worked them out.
class BillView extends StatelessWidget {
  const BillView(this.bill, {super.key});
  final Bill bill;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    // The amount drops below its label when the two do not fit side by side.
    Widget row(String label, String amount, {TextStyle? style}) => SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 12,
        children: [
          Text(label, style: style),
          Text(amount, style: style),
        ],
      ),
    );
    final saving = BomboText.body.copyWith(color: BomboColors.mintDark);
    return Column(
      spacing: 6,
      children: [
        for (final line in bill.lines)
          row(
            line.quantity == 1
                ? line.name.of(language)
                : '${line.name.of(language)} × ${line.quantity}',
            texts.iqd(line.unitPrice * line.quantity),
          ),
        if (bill.total != bill.subtotal) ...[
          const Divider(color: BomboColors.line),
          row(texts.subtotal, texts.iqd(bill.subtotal)),
        ],
        if (bill.discount > 0)
          row(texts.discount, '− ${texts.iqd(bill.discount)}', style: saving),
        if (bill.freeWashValue > 0)
          row(
            texts.freeWash,
            '− ${texts.iqd(bill.freeWashValue)}',
            style: saving,
          ),
        const Divider(color: BomboColors.line),
        row(texts.total, texts.iqd(bill.total), style: BomboText.h3),
      ],
    );
  }
}

void say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// A yes-or-no question before something that cannot be undone.
Future<bool> askFirst(
  BuildContext context, {
  required String question,
  required String yes,
  required String no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(question, style: BomboText.h3),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(no),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              yes,
              style: const TextStyle(color: BomboColors.bomboDark),
            ),
          ),
        ],
      ),
    ) ??
    false;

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

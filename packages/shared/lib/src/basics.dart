import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

/// Fetches the next page of a list.
class MoreButton extends ConsumerStatefulWidget {
  const MoreButton(this.onMore, {super.key});
  final Future<void> Function() onMore;
  @override
  ConsumerState<MoreButton> createState() => _MoreButtonState();
}

class _MoreButtonState extends ConsumerState<MoreButton> with Submitting {
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return TextButton(
      onPressed: busy ? null : () => submit(widget.onMore),
      child: Text(
        busy ? texts.loading : anyProblem(texts.error) ?? texts.showMore,
      ),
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

/// The whole number typed in [field], in any digits, or null.
int? numberIn(TextEditingController field) =>
    int.tryParse(latinDigits(field.text).replaceAll(RegExp(r'[\s,٬،]'), ''));

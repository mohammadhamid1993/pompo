import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';

/// Opens the station's messages. Shown to signed-in customers only.
class InboxButton extends ConsumerWidget {
  const InboxButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(sessionProvider).value == null) return const SizedBox();
    final loaded = ref.watch(messagesProvider).hasValue;
    final unread = loaded ? ref.read(messagesProvider.notifier).unread : 0;
    return Badge(
      isLabelVisible: unread > 0,
      label: Text('$unread'),
      backgroundColor: BomboColors.bomboDark,
      child: BomboRoundButton(
        icon: 'bell',
        tooltip: AppTexts.of(context).inbox,
        onPressed: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const InboxScreen()));
          if (context.mounted) ref.invalidate(messagesProvider);
        },
      ),
    );
  }
}

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});
  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  bool _marked = false;

  /// Once the new ones are on the screen. They stay highlighted until the page
  /// is left; only the badge clears.
  Future<void> _markRead() async {
    if (_marked) return;
    _marked = true;
    try {
      await ref.read(apiProvider).markMessagesRead();
    } on ApiException {
      _marked = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final messages = ref.watch(messagesProvider);
    if (messages.hasValue && ref.read(messagesProvider.notifier).unread > 0) {
      _markRead();
    }
    return FormPage(
      mood: BomboMood.happy,
      title: texts.inbox,
      onRefresh: () {
        _marked = false;
        return ref.refresh(messagesProvider.future);
      },
      children: [
        AsyncBody(
          messages,
          onRetry: () => ref.invalidate(messagesProvider),
          builder: (list) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (list.items.isEmpty)
                Text(texts.inboxEmpty, textAlign: TextAlign.center),
              for (final message in list.items)
                BomboChoice(
                  selected: !message.isRead,
                  onTap: null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(message.title, style: BomboText.h3),
                      Text(message.body),
                      Text(
                        '${texts.dayOf(message.at)} · ${clockOf(message.at)}',
                        style: BomboText.small.copyWith(
                          color: BomboColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              if (list.nextCursor != null)
                MoreButton(ref.read(messagesProvider.notifier).more),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'parts.dart';

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return AdminPage(
      title: texts.inbox,
      actions: [
        ActionButton(
          texts.newMessage,
          icon: 'plus',
          main: true,
          onPressed: () => open<void>(context, const MessageForm()),
        ),
      ],
      children: [
        Text(texts.messagesNote, style: muted),
        AsyncBody(
          ref.watch(campaignsProvider),
          onRetry: () => ref.invalidate(campaignsProvider),
          builder: (campaigns) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (campaigns.isEmpty) Text(texts.inboxEmpty),
              CardGrid(
                children: [
                  for (final campaign in campaigns)
                    BomboCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 6,
                        children: [
                          Text(
                            campaign.title.of(language),
                            style: BomboText.h3,
                          ),
                          Text(campaign.body.of(language)),
                          switch (campaign.status) {
                            'sent' => Tag(
                              texts.sentTo(
                                campaign.recipients,
                                campaign.readers,
                              ),
                              good: true,
                            ),
                            'cancelled' => Tag(
                              texts.statusCancelled,
                              warns: true,
                            ),
                            _ => Tag(
                              texts.scheduledFor(momentOf(campaign.sendAt)),
                            ),
                          },
                          if (campaign.status == 'sent')
                            Text(momentOf(campaign.sendAt), style: muted),
                          if (campaign.status == 'scheduled')
                            Doing(
                              texts.cancel,
                              () => ref
                                  .read(apiProvider)
                                  .cancelCampaign(campaign.id),
                              danger: true,
                              ask: texts.cancelAsk,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String momentOf(int at) => '${dateOf(at)} ${clockOf(at)}';

class MessageForm extends ConsumerStatefulWidget {
  const MessageForm({super.key});
  @override
  ConsumerState<MessageForm> createState() => _MessageFormState();
}

class _MessageFormState extends ConsumerState<MessageForm> {
  final _title = Text3Edit(), _body = Text3Edit();
  int? _sendAt;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final day = await pickDay(context, _sendAt);
    if (day == null || !mounted) return;
    final time = await pickTime(context, 18 * 60);
    if (time == null || !mounted) return;
    setState(() => _sendAt = day + time * 60);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), at = _sendAt;
    return EditPage(
      title: texts.newMessage,
      saveLabel: at == null ? texts.send : texts.schedule,
      ask: () => texts.sendAsk,
      snapshot: () => {
        'title': _title.value,
        'body': _body.value,
        'sendAt': _sendAt,
      },
      onSave: (values) => ref.read(apiProvider).save('campaigns', null, values),
      fields: (problem) => [
        Text(texts.messagesNote),
        ..._title.fields((
          texts.titleAr,
          texts.titleEn,
          texts.titleCkb,
        ), error: problem('title')),
        ..._body.fields(
          (texts.bodyAr, texts.bodyEn, texts.bodyCkb),
          error: problem('body'),
          lines: 3,
        ),
        Choices(
          options: {false: texts.sendNow, true: texts.sendLater},
          value: at != null,
          onChanged: (later) =>
              later ? _pick() : setState(() => _sendAt = null),
        ),
        if (at != null) Text(texts.scheduledFor(momentOf(at))),
        if (problem('sendAt') case final text?) BomboProblem(text),
      ],
    );
  }
}

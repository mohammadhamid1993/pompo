import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'form_page.dart';

class LoyaltyScreen extends ConsumerWidget {
  const LoyaltyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final account = ref.watch(sessionProvider).value;
    return FormPage(
      isTab: true,
      mood: BomboMood.shiny,
      title: texts.loyaltyTitle,
      onRefresh: account == null
          ? null
          : () => ref.refresh(loyaltyProvider.future),
      children: [
        if (account == null)
          const SignInPrompt()
        else ...[
          AsyncBody(
            ref.watch(loyaltyProvider),
            onRetry: () => ref.invalidate(loyaltyProvider),
            builder: _Card.new,
          ),
          BomboCard(
            child: Column(
              spacing: 8,
              children: [
                Text(texts.myQr, style: BomboText.h2),
                Text(texts.myQrBody, textAlign: TextAlign.center),
                QrImageView(
                  data: account.qrToken,
                  size: 190,
                  semanticsLabel: texts.myQr,
                  eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: BomboColors.ink,
                  ),
                  dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: BomboColors.ink,
                  ),
                ),
              ],
            ),
          ),
          if (ref.watch(loyaltyProvider).value case final loyalty?)
            _History(loyalty.history),
        ],
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card(this.loyalty);
  final Loyalty loyalty;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    // A full card stays full until the free wash is used.
    final filled = loyalty.freeWashes > 0
        ? loyalty.freeAfter
        : loyalty.stamps.clamp(0, loyalty.freeAfter);
    return BomboCard(
      child: Column(
        spacing: 12,
        children: [
          Semantics(
            label: texts.stampsProgress(filled),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < loyalty.freeAfter; i++)
                  _Stamp(on: i < filled, icon: 'drop'),
                _Stamp(on: loyalty.freeWashes > 0, icon: 'gift'),
              ],
            ),
          ),
          Text(
            loyalty.freeWashes > 0
                ? texts.freeReady
                : texts.stampsLeft(loyalty.freeAfter - filled),
            style: BomboText.h3,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.on, required this.icon});
  final bool on;
  final String icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? BomboColors.sponge : BomboColors.foam,
      border: Border.all(
        color: on ? BomboColors.spongeDark : BomboColors.line,
        width: 2,
      ),
    ),
    child: BomboIcon(icon, color: on ? BomboColors.ink : BomboColors.line),
  );
}

class _History extends StatelessWidget {
  const _History(this.history);
  final List<LoyaltyEntry> history;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final muted = BomboText.small.copyWith(color: BomboColors.inkSoft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(texts.washHistory, style: BomboText.h2),
        if (history.isEmpty) Text(texts.noHistory),
        for (final entry in history)
          BomboCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(switch (entry.kind) {
                        'earn' =>
                          entry.services.map((s) => s.of(language)).join('، '),
                        'redeem' => texts.entryRedeem,
                        _ => texts.entryCorrection,
                      }, style: BomboText.h3),
                      if (entry.vehicle case final vehicle?) Text(vehicle),
                      Text(dateOf(entry.at), style: muted),
                    ],
                  ),
                ),
                Text(
                  entry.delta > 0 ? '+${entry.delta}' : '${entry.delta}',
                  textDirection: TextDirection.ltr,
                  style: BomboText.h2.copyWith(
                    color: entry.delta > 0
                        ? BomboColors.mintDark
                        : BomboColors.bomboDark,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

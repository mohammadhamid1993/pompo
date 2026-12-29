import 'dart:async';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// First run, and again from the home screen when [onDone] is given.
class LanguageScreen extends ConsumerStatefulWidget {
  const LanguageScreen({super.key, this.onDone});
  final VoidCallback? onDone;
  @override
  ConsumerState<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends ConsumerState<LanguageScreen> {
  late Locale _choice = ref.read(localeProvider) ?? const Locale('ar');

  Future<void> _confirm() async {
    await ref.read(localeProvider.notifier).choose(_choice);
    unawaited(ref.read(sessionProvider.notifier).syncLocale());
    widget.onDone?.call();
  }

  @override
  Widget build(BuildContext context) {
    // The page follows the highlighted language, so the choice can be judged.
    return Localizations.override(
      context: context,
      locale: _choice,
      child: Builder(
        builder: (context) {
          final texts = AppTexts.of(context);
          return Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const PoolHeader(
                    bubbles: [
                      (.13, .3, 22), (.87, .25, 30), //
                      (.82, .55, 12), (.15, .62, 14),
                    ],
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 32, 20, 52),
                      child: Center(child: Bombo(BomboMood.wink, size: 230)),
                    ),
                  ),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              texts.helloBombo,
                              style: BomboText.h1,
                              textAlign: TextAlign.center,
                            ),
                            Text(
                              texts.askLanguage,
                              style: BomboText.body.copyWith(
                                color: BomboColors.inkSoft,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            for (final MapEntry(:key, :value)
                                in bomboLocales.entries) ...[
                              BomboChoice(
                                selected: key == _choice,
                                onTap: () => setState(() => _choice = key),
                                child: SizedBox(
                                  height: 30,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(value, style: BomboText.h3),
                                      ),
                                      if (key == _choice)
                                        const BomboIcon(
                                          'check',
                                          color: BomboColors.deep,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            const SizedBox(height: 12),
                            BomboButton(
                              label: texts.start,
                              onPressed: _confirm,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

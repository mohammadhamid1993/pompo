import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class LanguageMenu extends ConsumerWidget {
  const LanguageMenu({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<Locale>(
    tooltip: AppTexts.of(context).changeLanguage,
    icon: const BomboIcon('globe', color: Colors.white),
    initialValue: Localizations.localeOf(context),
    onSelected: ref.read(localeProvider.notifier).choose,
    itemBuilder: (_) => [
      for (final MapEntry(:key, :value) in bomboLocales.entries)
        PopupMenuItem(value: key, child: Text(value)),
    ],
  );
}

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Read-only, public information until the manager can sign in: whether the
/// service answers, and which prices are still missing.
class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final catalog = ref.watch(catalogProvider);
    final current = Localizations.localeOf(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: BomboColors.ink,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: SafeArea(
              bottom: false,
              child: Row(
                spacing: 12,
                children: [
                  const Bombo(BomboMood.happy, size: 56),
                  Expanded(
                    child: Text(
                      texts.adminTitle,
                      style: BomboText.h2.copyWith(color: Colors.white),
                    ),
                  ),
                  PopupMenuButton<Locale>(
                    tooltip: texts.changeLanguage,
                    icon: const BomboIcon('globe', color: Colors.white),
                    initialValue: current,
                    onSelected: ref.read(localeProvider.notifier).choose,
                    itemBuilder: (_) => [
                      for (final MapEntry(:key, :value) in bomboLocales.entries)
                        PopupMenuItem(value: key, child: Text(value)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: switch (catalog) {
                  AsyncValue(isLoading: true, hasValue: false) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48),
                      child: CircularProgressIndicator(
                        semanticsLabel: texts.loading,
                      ),
                    ),
                  ),
                  AsyncValue(:final error?) => _failure(texts, error, ref),
                  AsyncValue(:final value?) => _Overview(value),
                  _ => const SizedBox(),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _failure(AppTexts texts, Object error, WidgetRef ref) {
    final offline = error is ApiException && error.isOffline;
    return Center(
      child: BomboMessage(
        mood: BomboMood.sad,
        title: offline ? texts.offlineTitle : texts.errorTitle,
        body: offline ? texts.offlineBody : texts.errorBody,
        actionLabel: texts.retry,
        onAction: () => ref.invalidate(catalogProvider),
      ),
    );
  }
}

class _Overview extends ConsumerWidget {
  const _Overview(this.catalog);
  final Catalog catalog;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final done = catalog.services.fold(0, (n, s) => n + s.prices.length);
    final total = catalog.services.length * catalog.vehicleClasses.length;
    final bold = BomboText.small.copyWith(fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Row(
          children: [
            Expanded(child: Text(texts.adminOverview, style: BomboText.h1)),
            BomboRoundButton(
              icon: 'refresh',
              tooltip: texts.refresh,
              onPressed: () => ref.invalidate(catalogProvider),
            ),
          ],
        ),
        BomboCard(
          child: Row(
            spacing: 12,
            children: [
              const BomboIcon('check', color: BomboColors.mintDark),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(texts.apiConnected, style: BomboText.h3),
                    Text(texts.pricedCount(done, total)),
                  ],
                ),
              ),
            ],
          ),
        ),
        Text(texts.ourServices, style: BomboText.h2),
        BomboCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: box.maxWidth),
                child: DataTable(
                  columnSpacing: 20,
                  headingRowHeight: 64,
                  columns: [
                    DataColumn(label: Text(texts.service, style: bold)),
                    for (final c in catalog.vehicleClasses)
                      DataColumn(label: Text(c.name.of(language), style: bold)),
                  ],
                  rows: [
                    for (final service in catalog.services)
                      DataRow(
                        cells: [
                          DataCell(
                            Row(
                              spacing: 10,
                              children: [
                                ServiceBadge(service.icon, size: 36),
                                Text(service.name.of(language), style: bold),
                              ],
                            ),
                          ),
                          for (final c in catalog.vehicleClasses)
                            DataCell(
                              Text(switch (service.prices[c.code]) {
                                final price? => texts.iqd(price.price),
                                null => '—',
                              }),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

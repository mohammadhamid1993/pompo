import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'parts.dart';
import 'shell.dart';

class OverviewPage extends ConsumerWidget {
  const OverviewPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return AdminPage(
      title: texts.navOverview,
      children: [
        AsyncBody(
          ref.watch(overviewProvider),
          onRetry: () => ref.invalidate(overviewProvider),
          builder: (overview) {
            final todo = [
              for (final (key, label, icon, section) in [
                ('inLane', texts.todoLane, 'car', Section.lane),
                ('unpaidWashes', texts.todoUnpaid, 'cash', Section.orders),
                ('openOrders', texts.todoHeld, 'box', Section.orders),
                ('passwordResets', texts.todoResets, 'key', Section.requests),
                ('plateClaims', texts.todoClaims, 'search', Section.requests),
                ('lowStock', texts.todoLowStock, 'shop', Section.products),
              ])
                if ((overview.todo[key] ?? 0) > 0)
                  BomboChoice(
                    selected: false,
                    onTap: () => goTo(context, ref, section),
                    child: Row(
                      spacing: 12,
                      children: [
                        BomboIcon(icon, color: BomboColors.deep),
                        Text('${overview.todo[key]}', style: BomboText.h2),
                        Expanded(child: Text(label)),
                      ],
                    ),
                  ),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                CardGrid(
                  minWidth: 220,
                  children: [
                    for (final (i, label) in [
                      texts.today, texts.thisWeek, texts.thisMonth, //
                    ].indexed)
                      StatTile(
                        label: label,
                        value: texts.iqd(overview.periods[i].sales),
                        note: texts.washesDone(overview.periods[i].washes),
                      ),
                  ],
                ),
                Text(texts.needsYou, style: BomboText.h2),
                if (todo.isEmpty)
                  BomboMessage(
                    mood: BomboMood.shiny,
                    title: texts.allDone,
                    body: '',
                  ),
                CardGrid(children: todo),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One number with its name.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.note,
  });
  final String label, value;
  final String? note;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: muted),
          Text(value, style: BomboText.h1),
          if (note case final note?) Text(note, style: muted),
        ],
      ),
    ),
  );
}

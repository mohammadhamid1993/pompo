import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'orders_page.dart';
import 'overview_page.dart';
import 'parts.dart';

enum _Span { today, week, month, custom }

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});
  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  _Span _span = _Span.today;
  DateTimeRange? _custom;

  DateTimeRange get _range {
    final today = calendarDay(nowSeconds);
    DateTime ago(int days) =>
        DateTime(today.year, today.month, today.day - days);
    return switch (_span) {
      _Span.today => DateTimeRange(start: today, end: today),
      // The week starts on Saturday, as in the overview.
      _Span.week => DateTimeRange(
        start: ago((today.weekday + 1) % 7),
        end: today,
      ),
      _Span.month => DateTimeRange(
        start: DateTime(today.year, today.month),
        end: today,
      ),
      _Span.custom => _custom!,
    };
  }

  Future<void> _choose(_Span span) async {
    if (span == _Span.custom) {
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2025),
        lastDate: calendarDay(nowSeconds),
        initialDateRange: _range,
      );
      if (range == null || !mounted) return;
      _custom = range;
    }
    setState(() => _span = span);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), range = _range;
    final from = dateOf(stationSeconds(range.start));
    final to = dateOf(stationSeconds(range.end));
    final query = 'from=$from&to=$to';
    return AdminPage(
      title: texts.navReports,
      children: [
        Choices(
          options: {
            _Span.today: texts.today,
            _Span.week: texts.thisWeek,
            _Span.month: texts.thisMonth,
            _Span.custom: texts.customRange,
          },
          value: _span,
          onChanged: _choose,
        ),
        Text(from == to ? from : '$from ← $to', style: BomboText.h3),
        AsyncBody(
          ref.watch(reportProvider(query)),
          onRetry: () => ref.invalidate(reportProvider(query)),
          builder: _report,
        ),
        Text(texts.cashReceived, style: BomboText.h2),
        PagedView(
          receiptsAt,
          'payments?$query',
          empty: texts.noSales,
          builder: (receipt) => BomboChoice(
            selected: false,
            onTap: () => open<void>(context, ManagedOrderPage(receipt.orderId)),
            child: Row(
              spacing: 12,
              children: [
                const BomboIcon('cash', color: BomboColors.mintDark),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(texts.iqd(receipt.amount), style: BomboText.h3),
                      Text(
                        '${texts.invoiceNumber(receipt.invoiceNumber)} · '
                        '${receipt.customer ?? texts.noName}',
                      ),
                      Text(
                        '${dateOf(receipt.at)} ${clockOf(receipt.at)}',
                        style: muted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _report(Report report) {
    final texts = AppTexts.of(context), totals = report.totals;
    final language = Localizations.localeOf(context).languageCode;
    int of(String key) => totals[key] ?? 0;
    // Past two months, single days are too thin to read.
    final byMonth = report.days.length > 62;
    final sums = <String, int>{};
    for (final (:day, :sales) in report.days) {
      final key = byMonth ? day.substring(0, 7) : day;
      sums[key] = (sums[key] ?? 0) + sales;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CardGrid(
          minWidth: 200,
          children: [
            StatTile(
              label: texts.sales,
              value: texts.iqd(of('sales')),
              note: '${texts.receipts}: ${of('count')}',
            ),
            StatTile(
              label: texts.completedWashes,
              value: '${of('completed')}',
              note: '${texts.walkIns}: ${of('walkIns')}',
            ),
            StatTile(
              label: texts.discountsGiven,
              value: texts.iqd(of('discount')),
            ),
            StatTile(
              label: texts.freeWashesGiven,
              value: '${of('freeWashes')}',
              note: texts.iqd(of('freeWashValue')),
            ),
            StatTile(
              label: texts.cancelledWashes,
              value: '${of('cancelled')}',
              note: '${texts.noShows}: ${of('noShows')}',
            ),
          ],
        ),
        if (sums.length > 1) ...[
          Text(
            byMonth ? texts.salesByMonth : texts.salesByDay,
            style: BomboText.h2,
          ),
          BomboCard(child: SalesChart(sums)),
          ReportTable(
            title: byMonth ? texts.salesByMonth : texts.salesByDay,
            columns: [texts.date, texts.amount],
            rows: [
              for (final MapEntry(:key, :value) in sums.entries)
                if (value > 0) [key, texts.iqd(value)],
            ],
          ),
        ],
        for (final (title, rows) in [
          (texts.appliesServices, report.services),
          (texts.appliesProducts, report.products),
          (texts.navPromotions, report.promotions),
        ])
          if (rows.isNotEmpty)
            ReportTable(
              title: title,
              columns: [texts.item, texts.quantity, texts.amount],
              rows: [
                for (final row in rows)
                  [
                    [row.name.of(language), ?row.code].join(' · '),
                    '${row.quantity}',
                    texts.iqd(row.amount),
                  ],
              ],
              isOpen: true,
            ),
      ],
    );
  }
}

class ReportTable extends StatelessWidget {
  const ReportTable({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    this.isOpen = false,
  });
  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final bool isOpen;
  @override
  Widget build(BuildContext context) => BomboCard(
    padding: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: ExpansionTile(
        title: Text(title, style: BomboText.h3),
        initiallyExpanded: isOpen,
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Table(
            columnWidths: const {0: FlexColumnWidth(2)},
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                children: [
                  for (final text in columns) Text(text, style: muted),
                ],
              ),
              for (final row in rows)
                TableRow(
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: BomboColors.line)),
                  ),
                  children: [
                    for (final text in row)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(text),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Sales over time, one column a day or a month. The exact amounts are in the
/// table under it and in the note on each column.
class SalesChart extends StatelessWidget {
  const SalesChart(this.sums, {super.key});
  final Map<String, int> sums;

  static const _height = 180.0;

  /// The smallest round number that no column passes.
  static int topOf(int most) {
    var unit = 1000;
    while (true) {
      for (final step in [unit, unit * 2, unit * 5]) {
        if (most <= step) return step;
      }
      unit *= 10;
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final most = sums.values.fold(0, (a, b) => a > b ? a : b);
    final top = topOf(most), days = sums.keys.toList();
    String short(String day) => day.length == 7
        ? day
        : '${int.parse(day.substring(8))}/${int.parse(day.substring(5, 7))}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(texts.iqd(top), style: muted),
        SizedBox(
          height: _height,
          child: Stack(
            children: [
              const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Divider(height: 1, thickness: 1, color: BomboColors.line),
                  Divider(height: 1, thickness: 1, color: BomboColors.line),
                  Divider(height: 1, thickness: 1, color: BomboColors.line),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final MapEntry(:key, :value) in sums.entries)
                    Expanded(
                      child: Tooltip(
                        message: '${short(key)}: ${texts.iqd(value)}',
                        triggerMode: TooltipTriggerMode.tap,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: value / top,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 24),
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              decoration: const BoxDecoration(
                                color: BomboColors.deep,
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final day in {days.first, days[days.length ~/ 2], days.last})
              Text(short(day), style: muted),
          ],
        ),
      ],
    );
  }
}

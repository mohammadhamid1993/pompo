import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'orders_page.dart';
import 'parts.dart';

class StationPage extends ConsumerWidget {
  const StationPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final station = ref.watch(stationProvider);
    if (station.value case final setup?) return _StationForm(setup);
    return AdminPage(
      title: AppTexts.of(context).navSettings,
      children: [
        AsyncBody(
          station,
          onRetry: () => ref.invalidate(stationProvider),
          builder: (_) => const SizedBox(),
        ),
      ],
    );
  }
}

class _StationForm extends ConsumerStatefulWidget {
  const _StationForm(this.setup);
  final StationSetup setup;
  @override
  ConsumerState<_StationForm> createState() => _StationFormState();
}

class _StationFormState extends ConsumerState<_StationForm> {
  late final Json _was = widget.setup.settings;
  late bool _paused = _was['bookingsPaused'] as bool;
  late int _step = _was['slotStepMin'] as int;
  late final _numbers = {
    for (final key in const ['lateGraceMin', 'reminderMin', 'bookingDaysAhead'])
      key: numberOf(_was[key] as int),
  };

  /// Copies, changed in place by the inputs.
  late final _hours = _copy('hours')
    ..sort((a, b) => _place(a).compareTo(_place(b)));
  late final _breaks = _copy('breaks');
  late final _closures = _copy('closures');

  List<Json> _copy(String key) => [
    for (final entry in _was[key] as List<dynamic>) {...entry as Json},
  ];

  /// Saturday comes first.
  static int _place(Json day) => ((day['weekday'] as int) + 1) % 7;

  @override
  void dispose() {
    for (final field in _numbers.values) {
      field.dispose();
    }
    super.dispose();
  }

  Widget _time(
    String label,
    int? minutes,
    ValueChanged<int> onChanged, {
    bool isEnd = false,
  }) => ActionButton(
    '$label ${minutes == null ? '—' : clock(minutes)}',
    icon: 'clock',
    onPressed: () async {
      final picked = await pickTime(context, minutes ?? 9 * 60);
      if (picked == null || !mounted) return;
      // Midnight closes the day it ends.
      setState(() => onChanged(isEnd && picked == 0 ? 24 * 60 : picked));
    },
  );

  Widget _remove(List<Json> list, Json entry) => IconButton(
    onPressed: () => setState(() => list.remove(entry)),
    tooltip: AppTexts.of(context).remove,
    icon: const BomboIcon('close', size: 20),
  );

  Future<void> _addClosure() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: calendarDay(nowSeconds),
      lastDate: DateTime(2100),
    );
    if (range == null || !mounted) return;
    setState(
      () => _closures.add({
        'firstDay': dateOf(stationSeconds(range.start)),
        'lastDay': dateOf(stationSeconds(range.end)),
        'reason': null,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    Widget row(List<Widget> children) => Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    return EditPage(
      title: texts.navSettings,
      snapshot: () => {
        'bookingsPaused': _paused,
        'slotStepMin': _step,
        for (final MapEntry(:key, :value) in _numbers.entries)
          key: numberIn(value),
        'hours': _hours,
        'breaks': _breaks,
        'closures': _closures,
      },
      onSave: ref.read(apiProvider).saveStation,
      fields: (problem) => [
        if (widget.setup.outsideHours case final orders
            when orders.isNotEmpty) ...[
          Text(texts.outsideHoursTitle, style: BomboText.h2),
          BomboProblem(texts.outsideHoursNote),
          for (final order in orders)
            BomboChoice(
              selected: false,
              onTap: () => open<void>(context, ManagedOrderPage(order.id)),
              child: WashSummary(order),
            ),
        ],
        Toggle(
          texts.pauseBookings,
          _paused,
          (value) => setState(() => _paused = value),
        ),
        Text(texts.hoursTitle, style: BomboText.h2),
        for (final day in _hours)
          BomboCard(
            child: row([
              SizedBox(
                width: 190,
                child: Toggle(
                  texts.dayName(day['weekday'] as int),
                  day['open'] as bool,
                  (value) => setState(() {
                    day['open'] = value;
                    if (value) {
                      day['opensMin'] ??= 9 * 60;
                      day['closesMin'] ??= 21 * 60;
                    }
                  }),
                ),
              ),
              if (day['open'] as bool) ...[
                _time(
                  texts.opens,
                  day['opensMin'] as int?,
                  (value) => day['opensMin'] = value,
                ),
                _time(
                  texts.closes,
                  day['closesMin'] as int?,
                  (value) => day['closesMin'] = value,
                  isEnd: true,
                ),
              ] else
                Text(texts.closed),
            ]),
          ),
        if (problem('hours') case final text?) BomboProblem(text),
        Text(texts.breaksTitle, style: BomboText.h2),
        for (final pause in _breaks)
          BomboCard(
            child: row([
              DropdownButton<int>(
                value: pause['weekday'] as int,
                onChanged: (day) => setState(() => pause['weekday'] = day),
                items: [
                  for (final day in const [6, 0, 1, 2, 3, 4, 5])
                    DropdownMenuItem(
                      value: day,
                      child: Text(texts.dayName(day)),
                    ),
                ],
              ),
              _time(
                '',
                pause['startsMin'] as int,
                (value) => pause['startsMin'] = value,
              ),
              _time(
                '',
                pause['endsMin'] as int,
                (value) => pause['endsMin'] = value,
                isEnd: true,
              ),
              _remove(_breaks, pause),
            ]),
          ),
        if (problem('breaks') case final text?) BomboProblem(text),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ActionButton(
            texts.addBreak,
            icon: 'plus',
            onPressed: () => setState(
              () => _breaks.add({
                'weekday': 5,
                'startsMin': 12 * 60,
                'endsMin': 13 * 60,
              }),
            ),
          ),
        ),
        Text(texts.closuresTitle, style: BomboText.h2),
        for (final closure in _closures)
          BomboCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        {closure['firstDay'], closure['lastDay']}.join(' ← '),
                        style: BomboText.h3,
                      ),
                    ),
                    _remove(_closures, closure),
                  ],
                ),
                _ReasonField(closure),
              ],
            ),
          ),
        if (problem('closures') case final text?) BomboProblem(text),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ActionButton(
            texts.addClosure,
            icon: 'plus',
            onPressed: _addClosure,
          ),
        ),
        Text(texts.queueRules, style: BomboText.h2),
        Choices(
          label: texts.slotStep,
          options: {
            for (final step in const [5, 10, 15, 20, 30, 60]) step: '$step',
          },
          value: _step,
          onChanged: (step) => setState(() => _step = step),
        ),
        for (final (key, label) in [
          ('lateGraceMin', texts.lateGrace),
          ('reminderMin', texts.reminderMin),
          ('bookingDaysAhead', texts.daysAhead),
        ])
          NumberField(label, _numbers[key]!, error: problem(key)),
      ],
    );
  }
}

/// Why the station is closed. Keeps its own text, so removing a closure above
/// this one does not move it.
class _ReasonField extends StatefulWidget {
  _ReasonField(this.closure) : super(key: ObjectKey(closure));
  final Json closure;
  @override
  State<_ReasonField> createState() => _ReasonFieldState();
}

class _ReasonFieldState extends State<_ReasonField> {
  late final TextEditingController _text = TextEditingController(
    text: widget.closure['reason'] as String?,
  )..addListener(() => widget.closure['reason'] = _text.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BomboField(label: AppTexts.of(context).closureReason, controller: _text);
}

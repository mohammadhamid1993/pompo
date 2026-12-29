import 'dart:async';
import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'shell.dart';

final muted = BomboText.small.copyWith(color: BomboColors.inkSoft);

Future<T?> open<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<T>(builder: (_) => page));

Future<bool> leaveUnsaved(BuildContext context) {
  final texts = AppTexts.of(context);
  return askFirst(
    context,
    question: texts.leaveAsk,
    yes: texts.leave,
    no: texts.back,
  );
}

/// The frame of every page. A section has the menu, a page opened from one has
/// a way back.
class AdminPage extends StatelessWidget {
  const AdminPage({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.maxWidth = 1100,
  });
  final String title;
  final List<Widget> children, actions;
  final double maxWidth;
  @override
  Widget build(BuildContext context) {
    final isSection = ModalRoute.of(context)?.isFirst ?? true;
    return Scaffold(
      drawer: isSection && !isWide(context) ? const NavDrawer() : null,
      appBar: AppBar(
        backgroundColor: BomboColors.ink,
        foregroundColor: Colors.white,
        title: Text(title, style: BomboText.h2.copyWith(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                if (actions.isNotEmpty)
                  Wrap(spacing: 12, runSpacing: 12, children: actions),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A smaller button than [BomboButton], for the many things a manager does.
class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.main = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final bool danger, main;
  @override
  Widget build(BuildContext context) {
    final color = danger ? BomboColors.bomboDark : BomboColors.deep;
    final (background, foreground) = main
        ? (color, Colors.white)
        : (Colors.white, color);
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledForegroundColor: BomboColors.inkSoft,
        disabledBackgroundColor: BomboColors.foam,
        side: BorderSide(
          color: onPressed == null ? BomboColors.line : color,
          width: 1.5,
        ),
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: BomboText.body.copyWith(fontWeight: FontWeight.w700),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (icon case final icon?)
            BomboIcon(
              icon,
              size: 20,
              color: onPressed == null ? BomboColors.inkSoft : foreground,
            ),
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// One of a few, side by side.
class Choices<T> extends StatelessWidget {
  const Choices({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
  });
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  final String? label;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [
      if (label case final label?) Text(label, style: BomboText.h3),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final MapEntry(:key, value: text) in options.entries)
            BomboChoice(
              selected: key == value,
              onTap: () => onChanged(key),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(text),
            ),
        ],
      ),
    ],
  );
}

class Toggle extends StatelessWidget {
  const Toggle(this.label, this.value, this.onChanged, {super.key});
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: 12,
      children: [
        Switch(value: value, onChanged: onChanged),
        Expanded(child: Text(label)),
      ],
    ),
  );
}

/// A small coloured word. The colour never says anything the word does not.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.warns = false, this.good = false});
  final String text;
  final bool warns, good;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    decoration: BoxDecoration(
      color: warns
          ? BomboColors.bomboPale
          : good
          ? BomboColors.mintPale
          : BomboColors.sky,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: BomboText.small),
  );
}

/// Cards in as many equal columns as fit.
class CardGrid extends StatelessWidget {
  const CardGrid({super.key, required this.children, this.minWidth = 340});
  final List<Widget> children;
  final double minWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = 12.0;
      final columns = ((box.maxWidth + gap) / (minWidth + gap)).floor().clamp(
        1,
        6,
      );
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// A long list, with its next page under it.
class PagedView<T> extends ConsumerWidget {
  const PagedView(
    this.lists,
    this.path, {
    super.key,
    required this.builder,
    required this.empty,
    this.minWidth = 340,
  });
  final Lists<T> lists;
  final String path, empty;
  final Widget Function(T item) builder;
  final double minWidth;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = lists(path);
    return AsyncBody(
      ref.watch(list),
      onRetry: () => ref.invalidate(list),
      builder: (page) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (page.items.isEmpty) Text(empty, textAlign: TextAlign.center),
          CardGrid(
            minWidth: minWidth,
            children: [for (final item in page.items) builder(item)],
          ),
          if (page.nextCursor != null) MoreButton(ref.read(list.notifier).more),
        ],
      ),
    );
  }
}

/// A button that does one thing at once and says when it could not.
class Doing extends ConsumerStatefulWidget {
  const Doing(
    this.label,
    this.action, {
    super.key,
    this.icon,
    this.danger = false,
    this.main = false,
    this.ask,
  });
  final String label;
  final Future<void> Function() action;
  final String? icon, ask;
  final bool danger, main;
  @override
  ConsumerState<Doing> createState() => _DoingState();
}

class _DoingState extends ConsumerState<Doing> with Submitting {
  Future<void> _do() async {
    final texts = AppTexts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (widget.ask case final question?) {
      final sure = await askFirst(
        context,
        question: question,
        yes: widget.label,
        no: texts.back,
      );
      if (!sure || !mounted) return;
    }
    // A refusal usually means the page is behind, so it is refreshed as well.
    await submit(() async {
      try {
        await widget.action();
      } on ApiException catch (error) {
        messenger.showSnackBar(
          SnackBar(content: Text(texts.error(error.code, field: error.field))),
        );
        rethrow;
      }
    });
    if (mounted) changed(ref);
  }

  @override
  Widget build(BuildContext context) => ActionButton(
    widget.label,
    icon: widget.icon,
    danger: widget.danger,
    main: widget.main,
    onPressed: busy ? null : _do,
  );
}

typedef Problem = String? Function(String field);

/// A page of inputs with one save button. [snapshot] is what would be saved:
/// leaving with a different one than at the start asks first.
class EditPage extends ConsumerStatefulWidget {
  const EditPage({
    super.key,
    required this.title,
    required this.snapshot,
    required this.onSave,
    required this.fields,
    this.saveLabel,
    this.ask,
  });
  final String title;
  final Json Function() snapshot;
  final Future<void> Function(Json values) onSave;
  final List<Widget> Function(Problem problem) fields;
  final String? saveLabel;

  /// A question before saving, or null when there is nothing to ask.
  final String? Function()? ask;
  @override
  ConsumerState<EditPage> createState() => _EditPageState();
}

class _EditPageState extends ConsumerState<EditPage> with Submitting {
  late String _saved;
  bool _isSection = false;

  @override
  void initState() {
    super.initState();
    _saved = jsonEncode(widget.snapshot());
  }

  bool _hasChanges() => jsonEncode(widget.snapshot()) != _saved;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isSection = ModalRoute.of(context)?.isFirst ?? false;
    if (_isSection) unsaved = _hasChanges;
  }

  @override
  void dispose() {
    if (_isSection) unsaved = null;
    super.dispose();
  }

  Future<void> _save() async {
    final texts = AppTexts.of(context), values = widget.snapshot();
    if (widget.ask?.call() case final question?) {
      final sure = await askFirst(
        context,
        question: question,
        yes: widget.saveLabel ?? texts.save,
        no: texts.back,
      );
      if (!sure || !mounted) return;
    }
    if (!await submit(() => widget.onSave(values)) || !mounted) return;
    changed(ref);
    say(context, texts.saved);
    if (_isSection) {
      setState(() => _saved = jsonEncode(values));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (_hasChanges() && !await leaveUnsaved(context)) return;
        if (context.mounted) Navigator.of(context).pop();
      },
      child: AdminPage(
        title: widget.title,
        maxWidth: 720,
        children: [
          ...widget.fields((field) => problem(field, texts.error)),
          if (anyProblem(texts.error) case final text?) BomboProblem(text),
          BomboButton(
            label: busy ? texts.loading : widget.saveLabel ?? texts.save,
            onPressed: busy ? null : _save,
          ),
        ],
      ),
    );
  }
}

/// The inputs for one text in the three languages.
class Text3Edit {
  Text3Edit([Text3? text])
    : _ar = TextEditingController(text: text?.ar),
      _en = TextEditingController(text: text?.en),
      _ckb = TextEditingController(text: text?.ckb);
  final TextEditingController _ar, _en, _ckb;
  Json get value => {'ar': _ar.text, 'en': _en.text, 'ckb': _ckb.text};
  void dispose() {
    _ar.dispose();
    _en.dispose();
    _ckb.dispose();
  }

  /// [labels] are for Arabic, English and Kurdish.
  List<Widget> fields(
    (String, String, String) labels, {
    String? error,
    int lines = 1,
  }) => [
    BomboField(label: labels.$1, controller: _ar, lines: lines, error: error),
    BomboField(label: labels.$2, controller: _en, lines: lines),
    BomboField(label: labels.$3, controller: _ckb, lines: lines),
  ];
}

class NumberField extends StatelessWidget {
  const NumberField(this.label, this.controller, {super.key, this.error});
  final String label;
  final TextEditingController controller;
  final String? error;
  @override
  Widget build(BuildContext context) => BomboField(
    label: label,
    controller: controller,
    error: error,
    keyboardType: const TextInputType.numberWithOptions(signed: true),
  );
}

TextEditingController numberOf(int? value) =>
    TextEditingController(text: value?.toString());

/// A day on the station's calendar, as the unix time it starts at.
class DayField extends StatelessWidget {
  const DayField(
    this.label,
    this.value,
    this.onChanged, {
    super.key,
    this.error,
  });
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;
  final String? error;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(label, style: BomboText.h3),
            ActionButton(
              value == null ? texts.noLimit : dateOf(value!),
              icon: 'calendar',
              onPressed: () async {
                final day = await pickDay(context, value);
                if (day != null) onChanged(day);
              },
            ),
            if (value != null)
              IconButton(
                onPressed: () => onChanged(null),
                tooltip: texts.remove,
                icon: const BomboIcon('close', size: 20),
              ),
          ],
        ),
        if (error case final error?)
          Text(
            error,
            style: BomboText.small.copyWith(color: BomboColors.bomboDark),
          ),
      ],
    );
  }
}

int get nowSeconds => DateTime.now().millisecondsSinceEpoch ~/ 1000;

/// A date without a time, so the device's own zone cannot shift it.
DateTime calendarDay(int seconds) {
  final time = stationTime(seconds);
  return DateTime(time.year, time.month, time.day);
}

Future<int?> pickDay(BuildContext context, int? value) async {
  final day = await showDatePicker(
    context: context,
    initialDate: calendarDay(value ?? nowSeconds),
    firstDate: DateTime(2025),
    lastDate: DateTime(2100),
  );
  return day == null ? null : stationSeconds(day);
}

/// Minutes into the day.
Future<int?> pickTime(BuildContext context, int minutes) async {
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60),
  );
  return time == null ? null : time.hour * 60 + time.minute;
}

/// Searches a moment after the typing stops, so a handheld scanner that types
/// a code works here too.
class SearchField extends StatefulWidget {
  const SearchField(this.label, this.onQuery, {super.key, this.suffix});
  final String label;
  final ValueChanged<String> onQuery;
  final Widget? suffix;
  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _text = TextEditingController();
  Timer? _wait;
  String _asked = '';

  @override
  void initState() {
    super.initState();
    _text.addListener(() {
      _wait?.cancel();
      _wait = Timer(const Duration(milliseconds: 400), _ask);
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _ask() {
    _wait?.cancel();
    final query = _text.text.trim();
    if (query != _asked) widget.onQuery(_asked = query);
  }

  @override
  Widget build(BuildContext context) => BomboField(
    label: widget.label,
    controller: _text,
    suffix: widget.suffix,
    onSubmitted: _ask,
  );
}

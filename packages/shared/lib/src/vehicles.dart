import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'basics.dart';

class VehicleTile extends StatelessWidget {
  const VehicleTile(this.vehicle, {super.key});
  final Vehicle vehicle;
  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      VehiclePicture(vehicle.classCode, width: 64),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${vehicle.make} ${vehicle.model}', style: BomboText.h3),
            Text(
              '${plateText(vehicle.plate)} · ${vehicle.color} · ${vehicle.year}',
              style: BomboText.small.copyWith(color: BomboColors.inkSoft),
            ),
          ],
        ),
      ),
    ],
  );
}

/// A car's details, as inputs. Who it belongs to is the caller's business.
class VehicleEditor extends ConsumerStatefulWidget {
  const VehicleEditor({
    super.key,
    this.vehicle,
    required this.onSave,
    required this.onRemove,
    required this.onDone,
  });
  final Vehicle? vehicle;
  final Future<void> Function(Map<String, Object?> values) onSave;

  /// Used only for a car that exists.
  final Future<void> Function() onRemove;
  final VoidCallback onDone;
  @override
  ConsumerState<VehicleEditor> createState() => _VehicleEditorState();
}

class _VehicleEditorState extends ConsumerState<VehicleEditor> with Submitting {
  late final _make = TextEditingController(text: widget.vehicle?.make);
  late final _model = TextEditingController(text: widget.vehicle?.model);
  late final _year = TextEditingController(
    text: widget.vehicle?.year.toString(),
  );
  late final _color = TextEditingController(text: widget.vehicle?.color);
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late String _classCode = widget.vehicle?.classCode ?? 'sedan';

  @override
  void dispose() {
    for (final field in [_make, _model, _year, _color, _plate]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final values = {
      'classCode': _classCode,
      'make': _make.text,
      'model': _model.text,
      'year': numberIn(_year),
      'color': _color.text,
      'plate': _plate.text,
    };
    if (await submit(() => widget.onSave(values))) widget.onDone();
  }

  Future<void> _remove() async {
    final texts = AppTexts.of(context);
    final sure = await askFirst(
      context,
      question: texts.removeCarAsk,
      yes: texts.remove,
      no: texts.cancel,
    );
    if (!sure || !mounted) return;
    if (await submit(widget.onRemove)) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final classes =
        ref.watch(catalogProvider).value?.vehicleClasses ??
        const <VehicleClass>[];
    Widget field(
      String name,
      String label,
      TextEditingController controller, {
      TextInputType? keyboard,
      VoidCallback? onSubmitted,
    }) => BomboField(
      label: label,
      controller: controller,
      keyboardType: keyboard,
      error: problem(name, texts.error),
      onSubmitted: onSubmitted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(texts.carSize, style: BomboText.h3),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final size in classes)
              BomboChoice(
                selected: size.code == _classCode,
                onTap: () => setState(() => _classCode = size.code),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    VehiclePicture(size.code, width: 40),
                    Flexible(
                      child: Text(
                        size.name.of(language),
                        style: BomboText.small,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        field('make', texts.carMake, _make),
        field('model', texts.carModel, _model),
        field('year', texts.carYear, _year, keyboard: TextInputType.number),
        field('color', texts.carColor, _color),
        field('plate', texts.carPlate, _plate, onSubmitted: _save),
        if (problem(null, texts.error) case final text?) BomboProblem(text),
        BomboButton(
          label: busy ? texts.loading : texts.save,
          onPressed: busy ? null : _save,
        ),
        if (widget.vehicle != null)
          TextButton(
            onPressed: busy ? null : _remove,
            child: Text(
              texts.remove,
              style: const TextStyle(color: BomboColors.bomboDark),
            ),
          ),
      ],
    );
  }
}

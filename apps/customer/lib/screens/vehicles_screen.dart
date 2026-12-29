import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';

Future<void> openVehicle(BuildContext context, [Vehicle? vehicle]) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => VehicleForm(vehicle: vehicle)),
    );

class VehiclesScreen extends ConsumerWidget {
  const VehiclesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.shiny,
      title: texts.myCars,
      onRefresh: () => ref.refresh(garageProvider.future),
      children: [
        AsyncBody(
          ref.watch(garageProvider),
          onRetry: () => ref.invalidate(garageProvider),
          builder: (garage) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (garage.vehicles.isEmpty && garage.openClaims.isEmpty)
                Text(texts.noCars, textAlign: TextAlign.center),
              for (final vehicle in garage.vehicles)
                BomboChoice(
                  selected: false,
                  onTap: () => openVehicle(context, vehicle),
                  child: VehicleTile(vehicle),
                ),
              for (final plate in garage.openClaims)
                BomboCard(child: Text(texts.claimWaiting(plate))),
              BomboButton(
                label: texts.addCar,
                icon: 'plus',
                onPressed: () => openVehicle(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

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
              '${vehicle.plate} · ${vehicle.color} · ${vehicle.year}',
              style: BomboText.small.copyWith(color: BomboColors.inkSoft),
            ),
          ],
        ),
      ),
    ],
  );
}

class VehicleForm extends ConsumerStatefulWidget {
  const VehicleForm({super.key, this.vehicle});
  final Vehicle? vehicle;
  @override
  ConsumerState<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<VehicleForm> with Submitting {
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
    final api = ref.read(apiProvider);
    final values = {
      'classCode': _classCode,
      'make': _make.text,
      'model': _model.text,
      'year': int.tryParse(latinDigits(_year.text.trim())),
      'color': _color.text,
      'plate': _plate.text,
    };
    var linked = true;
    final done = await submit(() async {
      if (widget.vehicle case final vehicle?) {
        await api.updateVehicle(vehicle.id, values);
      } else {
        linked = await api.addVehicle(values);
      }
    });
    if (!done || !mounted) return;
    ref.invalidate(garageProvider);
    if (!linked) say(context, AppTexts.of(context).claimOpened);
    Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    final sure = await askFirst(
      context,
      question: texts.removeCarAsk,
      yes: texts.remove,
      no: texts.cancel,
    );
    if (!sure || !mounted) return;
    if (!await submit(() => api.removeVehicle(widget.vehicle!.id))) return;
    ref.invalidate(garageProvider);
    if (mounted) Navigator.of(context).pop();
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
    return FormPage(
      mood: BomboMood.happy,
      title: widget.vehicle == null ? texts.addCar : texts.editCar,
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

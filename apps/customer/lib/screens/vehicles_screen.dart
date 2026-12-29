import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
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

class VehicleForm extends ConsumerWidget {
  const VehicleForm({super.key, this.vehicle});
  final Vehicle? vehicle;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    var linked = true;
    return FormPage(
      mood: BomboMood.happy,
      title: vehicle == null ? texts.addCar : texts.editCar,
      children: [
        VehicleEditor(
          vehicle: vehicle,
          onSave: (values) async => vehicle == null
              ? linked = await api.addVehicle(values)
              : await api.updateVehicle(vehicle!.id, values),
          onRemove: () => api.removeVehicle(vehicle!.id),
          onDone: () {
            ref.invalidate(garageProvider);
            if (!linked) say(context, texts.claimOpened);
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

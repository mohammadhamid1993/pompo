import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'parts.dart';

class ServicesPage extends ConsumerWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final classes =
        ref.watch(catalogProvider).value?.vehicleClasses ??
        const <VehicleClass>[];
    return AdminPage(
      title: texts.navServices,
      actions: [
        ActionButton(
          texts.addService,
          icon: 'plus',
          main: true,
          onPressed: () => open<void>(context, const ServiceForm()),
        ),
      ],
      children: [
        AsyncBody(
          ref.watch(servicesProvider),
          onRetry: () => ref.invalidate(servicesProvider),
          builder: (services) => CardGrid(
            children: [
              for (final service in services)
                BomboChoice(
                  selected: false,
                  onTap: () => open<void>(
                    context,
                    ServiceForm(
                      // Opened again after a change, it starts from the new one.
                      service: service,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      ServiceBadge(service.icon),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name.of(language),
                              style: BomboText.h3,
                            ),
                            if (!service.active) Tag(texts.hidden, warns: true),
                            for (final size in classes)
                              Text(
                                '${size.name.of(language)}: '
                                '${switch (service.prices[size.code]) {
                                  final price? => '${texts.iqd(price.price)} · ${texts.minutes(price.durationMin)}',
                                  _ => '—',
                                }}',
                                style: muted,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Pictures already sent to the station, and a button for more.
class PicturesField extends ConsumerStatefulWidget {
  const PicturesField({
    super.key,
    required this.ids,
    required this.purpose,
    required this.max,
    required this.onChanged,
  });
  final List<String> ids;
  final String purpose;
  final int max;
  final ValueChanged<List<String>> onChanged;
  @override
  ConsumerState<PicturesField> createState() => _PicturesFieldState();
}

class _PicturesFieldState extends ConsumerState<PicturesField> with Submitting {
  Future<void> _add() async {
    final api = ref.read(apiProvider);
    final bytes = await pickPicture(context);
    if (bytes == null || !mounted) return;
    await submit(() async {
      final id = await api.uploadPhoto(bytes, purpose: widget.purpose);
      if (mounted) widget.onChanged([...widget.ids, id]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(texts.pictures, style: BomboText.h3),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final id in widget.ids)
              Stack(
                children: [
                  MediaPicture(id, size: 96),
                  BomboRoundButton(
                    icon: 'close',
                    tooltip: texts.removePhoto,
                    onPressed: () => widget.onChanged([
                      for (final other in widget.ids)
                        if (other != id) other,
                    ]),
                  ),
                ],
              ),
            if (widget.ids.length < widget.max)
              ActionButton(
                busy ? texts.loading : texts.addPhoto,
                icon: 'camera',
                onPressed: busy ? null : _add,
              ),
          ],
        ),
        if (anyProblem(texts.error) case final text?) BomboProblem(text),
      ],
    );
  }
}

class ServiceForm extends ConsumerStatefulWidget {
  const ServiceForm({super.key, this.service});
  final ServiceSetup? service;
  @override
  ConsumerState<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends ConsumerState<ServiceForm> {
  late final _was = widget.service;
  late final _name = Text3Edit(_was?.name);
  late final _description = Text3Edit(_was?.description);
  late final _position = numberOf(_was?.position ?? 100);
  late String _icon = _was?.icon ?? 'drop';
  late bool _active = _was?.active ?? true, _isWash = _was?.isWash ?? true;
  late List<String> _images = _was?.imageIds ?? const [];
  late final _prices = {
    for (final size
        in ref.read(catalogProvider).value?.vehicleClasses ??
            const <VehicleClass>[])
      size: (
        numberOf(_was?.prices[size.code]?.price),
        numberOf(_was?.prices[size.code]?.durationMin),
      ),
  };

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _position.dispose();
    for (final (price, time) in _prices.values) {
      price.dispose();
      time.dispose();
    }
    super.dispose();
  }

  Json _values() => {
    'name': _name.value,
    'description': _description.value,
    'position': numberIn(_position),
    'icon': _icon,
    'active': _active,
    'isWash': _isWash,
    'imageIds': _images,
    'prices': {
      for (final MapEntry(:key, value: (price, time)) in _prices.entries)
        // One without the other is a mistake for the API to name.
        if (price.text.trim().isNotEmpty || time.text.trim().isNotEmpty)
          key.code: {'price': numberIn(price), 'durationMin': numberIn(time)},
    },
  };

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return EditPage(
      title: _was == null ? texts.addService : texts.editService,
      snapshot: _values,
      onSave: (values) =>
          ref.read(apiProvider).save('services', _was?.id, values),
      fields: (problem) => [
        Toggle(texts.visible, _active, (v) => setState(() => _active = v)),
        ..._name.fields((
          texts.nameAr,
          texts.nameEn,
          texts.nameCkb,
        ), error: problem('name')),
        ..._description.fields(
          (texts.descriptionAr, texts.descriptionEn, texts.descriptionCkb),
          error: problem('description'),
          lines: 2,
        ),
        Text(texts.pricesAndTimes, style: BomboText.h2),
        Text(texts.pricesNote, style: muted),
        for (final MapEntry(:key, value: (price, time)) in _prices.entries)
          BomboCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    VehiclePicture(key.code, width: 48),
                    Expanded(
                      child: Text(key.name.of(language), style: BomboText.h3),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(child: NumberField(texts.priceIqd, price)),
                    Expanded(child: NumberField(texts.durationMin, time)),
                  ],
                ),
              ],
            ),
          ),
        if (problem('prices') case final text?) BomboProblem(text),
        Text(texts.icon, style: BomboText.h3),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final icon in ServiceBadge.icons)
              Semantics(
                label: icon,
                child: BomboChoice(
                  selected: icon == _icon,
                  onTap: () => setState(() => _icon = icon),
                  padding: const EdgeInsets.all(8),
                  child: ServiceBadge(icon, size: 44),
                ),
              ),
          ],
        ),
        PicturesField(
          ids: _images,
          purpose: 'service',
          max: 5,
          onChanged: (ids) => setState(() => _images = ids),
        ),
        Toggle(texts.countsAsWash, _isWash, (v) => setState(() => _isWash = v)),
        NumberField(texts.position, _position, error: problem('position')),
      ],
    );
  }
}

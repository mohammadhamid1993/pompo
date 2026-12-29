import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'parts.dart';

class PromotionsPage extends ConsumerWidget {
  const PromotionsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return AdminPage(
      title: texts.navPromotions,
      actions: [
        ActionButton(
          texts.addPromotion,
          icon: 'plus',
          main: true,
          onPressed: () => open<void>(context, const PromotionForm()),
        ),
      ],
      children: [
        AsyncBody(
          ref.watch(promotionsProvider),
          onRetry: () => ref.invalidate(promotionsProvider),
          builder: (promotions) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (promotions.isEmpty) Text(texts.noPromotions),
              CardGrid(
                children: [
                  for (final promotion in promotions)
                    BomboChoice(
                      selected: false,
                      onTap: () => open<void>(
                        context,
                        PromotionForm(promotion: promotion),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            promotion.name.of(language),
                            style: BomboText.h3,
                          ),
                          Text(
                            offerSummary(
                              texts,
                              isPercent: promotion.isPercent,
                              value: promotion.value,
                              weekday: promotion.weekday,
                              minTotal: promotion.minTotal,
                              endsAt: promotion.endsAt,
                            ),
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Tag(promotion.code ?? texts.byItself),
                              promotion.active
                                  ? Tag(texts.active, good: true)
                                  : Tag(texts.stopped, warns: true),
                              Tag(texts.usedTimes(promotion.uses)),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PromotionForm extends ConsumerStatefulWidget {
  const PromotionForm({super.key, this.promotion});
  final Promotion? promotion;
  @override
  ConsumerState<PromotionForm> createState() => _PromotionFormState();
}

class _PromotionFormState extends ConsumerState<PromotionForm> {
  late final _was = widget.promotion;
  late final _name = Text3Edit(_was?.name);
  late bool _active = _was?.active ?? true, _hasCode = _was?.code != null;
  late bool _isPercent = _was?.isPercent ?? true;
  late final _code = TextEditingController(text: _was?.code);
  late final _value = numberOf(_was?.value);
  late final _minTotal = numberOf(_was?.minTotal ?? 0);
  late final _maxUses = numberOf(_was?.maxUses);
  late final _maxPerUser = numberOf(_was?.maxUsesPerUser);
  late int? _weekday = _was?.weekday;
  late int? _startsAt = _was?.startsAt, _endsAt = _was?.endsAt;
  late String _appliesTo = _was?.appliesTo ?? 'all';
  late final Set<String> _targets = {...?_was?.targets};

  @override
  void dispose() {
    _name.dispose();
    for (final field in [_code, _value, _minTotal, _maxUses, _maxPerUser]) {
      field.dispose();
    }
    super.dispose();
  }

  /// Empty means no limit, but what is typed wrongly must not.
  Object? _limit(TextEditingController field) =>
      field.text.trim().isEmpty ? null : numberIn(field) ?? field.text;

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return EditPage(
      title: _was == null ? texts.addPromotion : texts.editPromotion,
      snapshot: () => {
        'name': _name.value,
        'active': _active,
        'code': _hasCode ? _code.text : null,
        'kind': _isPercent ? 'percent' : 'amount',
        'value': numberIn(_value),
        'minTotal': numberIn(_minTotal),
        'maxUses': _limit(_maxUses),
        'maxUsesPerUser': _limit(_maxPerUser),
        'weekday': _weekday,
        'startsAt': _startsAt,
        'endsAt': _endsAt,
        'appliesTo': _appliesTo,
        if (_appliesTo == 'selected') 'targets': _targets.toList(),
      },
      onSave: (values) =>
          ref.read(apiProvider).save('promotions', _was?.id, values),
      fields: (problem) => [
        Toggle(texts.active, _active, (v) => setState(() => _active = v)),
        ..._name.fields((
          texts.nameAr,
          texts.nameEn,
          texts.nameCkb,
        ), error: problem('name')),
        Choices(
          options: {false: texts.byItself, true: texts.withCode},
          value: _hasCode,
          onChanged: (value) => setState(() => _hasCode = value),
        ),
        if (_hasCode)
          BomboField(
            label: texts.coupon,
            controller: _code,
            hint: texts.codeHint,
            error: problem('code'),
            leftToRight: true,
          ),
        Choices(
          options: {true: texts.percent, false: texts.fixedAmount},
          value: _isPercent,
          onChanged: (value) => setState(() => _isPercent = value),
        ),
        NumberField(
          _isPercent ? texts.percentValue : texts.amountValue,
          _value,
          error: problem('value'),
        ),
        Choices(
          label: texts.appliesTo,
          options: {
            'all': texts.appliesAll,
            'services': texts.appliesServices,
            'products': texts.appliesProducts,
            'selected': texts.appliesSelected,
          },
          value: _appliesTo,
          onChanged: (value) => setState(() => _appliesTo = value),
        ),
        if (_appliesTo == 'selected') ...[
          for (final (id, name) in [
            for (final s
                in ref.watch(servicesProvider).value ?? const <ServiceSetup>[])
              (s.id, s.name),
            for (final p
                in ref.watch(allProductsProvider).value ??
                    const <ProductSetup>[])
              (p.id, p.name),
          ])
            CheckboxListTile(
              value: _targets.contains(id),
              title: Text(name.of(language)),
              onChanged: (value) => setState(
                () => value! ? _targets.add(id) : _targets.remove(id),
              ),
            ),
          if (problem('targets') case final text?) BomboProblem(text),
        ],
        NumberField(texts.minTotal, _minTotal, error: problem('minTotal')),
        Choices<int?>(
          label: texts.weekdayOnly,
          options: {
            null: texts.anyDay,
            for (var day = 0; day < 7; day++) day: texts.dayName(day),
          },
          value: _weekday,
          onChanged: (day) => setState(() => _weekday = day),
        ),
        DayField(
          texts.startsOn,
          _startsAt,
          (day) => setState(() => _startsAt = day),
        ),
        // Saved as the first moment without the offer, shown as its last day.
        DayField(
          texts.endsOn,
          _endsAt == null ? null : _endsAt! - 1,
          (day) => setState(
            () => _endsAt = day == null
                ? null
                : stationSeconds(calendarDay(day), 24 * 60),
          ),
          error: problem('endsAt'),
        ),
        NumberField(texts.maxUses, _maxUses, error: problem('maxUses')),
        NumberField(
          texts.maxUsesPerUser,
          _maxPerUser,
          error: problem('maxUsesPerUser'),
        ),
      ],
    );
  }
}

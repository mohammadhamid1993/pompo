import 'dart:math';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:material_ui/material_ui.dart';

import 'pictures.dart';

/// How many of each product, by id.
typedef Cart = Map<String, int>;

List<Map<String, Object>> cartLines(Cart cart) => [
  for (final MapEntry(:key, :value) in cart.entries)
    if (value > 0) {'id': key, 'quantity': value},
];

/// Forgets products the station no longer sells.
void keepSold(Cart cart, List<Product>? products) {
  if (products == null) return;
  final sold = {for (final product in products) product.id};
  cart.removeWhere((id, _) => !sold.contains(id));
}

class ProductList extends StatelessWidget {
  const ProductList({
    super.key,
    required this.products,
    required this.cart,
    required this.onChanged,
  });
  final List<Product> products;
  final Cart cart;
  final void Function(String id, int quantity) onChanged;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final muted = BomboText.small.copyWith(color: BomboColors.inkSoft);
    return Column(
      spacing: 12,
      children: [
        for (final product in products)
          BomboCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 12,
              children: [
                MediaPicture(product.imageId, size: 72),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name.of(language), style: BomboText.h3),
                      if (product.description.of(language) case final text
                          when text.isNotEmpty)
                        Text(text, style: muted),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                texts.iqd(product.price),
                                style: BomboText.body.copyWith(
                                  color: BomboColors.deep,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                product.stock == 0
                                    ? texts.soldOut
                                    : texts.inStock(product.stock),
                                style: muted,
                              ),
                            ],
                          ),
                          if (product.stock > 0 || (cart[product.id] ?? 0) > 0)
                            BomboStepper(
                              value: cart[product.id] ?? 0,
                              max: min(product.stock, 99),
                              onChanged: (n) => onChanged(product.id, n),
                              addLabel: texts.addOne,
                              removeLabel: texts.removeOne,
                            ),
                        ],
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

/// In the catalogue's order, so equal choices ask the same question.
String servicesKey(Set<String> chosen, List<WashService> services) =>
    services.map((s) => s.id).where(chosen.contains).join(',');

/// Adds or takes away [service], and whatever cannot stand beside it.
void toggleService(
  Set<String> chosen,
  WashService service,
  List<WashService> services,
) {
  if (chosen.remove(service.id)) return;
  chosen
    ..removeAll(service.includes)
    ..removeWhere(
      (id) =>
          services.any((s) => s.id == id && s.includes.contains(service.id)),
    )
    ..add(service.id);
}

/// The services this size of car can have, with their prices.
class ServicePicker extends StatelessWidget {
  const ServicePicker({
    super.key,
    required this.services,
    required this.classCode,
    required this.chosen,
    required this.onTap,
  });
  final List<WashService> services;
  final String classCode;
  final Set<String> chosen;
  final ValueChanged<WashService> onTap;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final service in services)
          if (service.prices[classCode] case final price?)
            BomboChoice(
              selected: chosen.contains(service.id),
              onTap: () => onTap(service),
              child: Row(
                spacing: 12,
                children: [
                  ServiceBadge(service.icon, size: 44),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(service.name.of(language), style: BomboText.h3),
                        Text(
                          '${texts.iqd(price.price)} · '
                          '${texts.minutes(price.durationMin)}',
                        ),
                      ],
                    ),
                  ),
                  if (chosen.contains(service.id))
                    const BomboIcon('check', color: BomboColors.deep),
                ],
              ),
            ),
        if (!services.any((s) => s.prices.containsKey(classCode)))
          Text(texts.priceSoon),
      ],
    );
  }
}

/// A day, then one of its free times. Changing the day clears the time.
class TimePicker extends StatefulWidget {
  const TimePicker({
    super.key,
    required this.slots,
    required this.value,
    required this.onChanged,
  });
  final Slots slots;
  final int? value;
  final ValueChanged<int?> onChanged;
  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  int _day = 0;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), slots = widget.slots;
    if (slots.days.isEmpty) {
      return BomboMessage(mood: BomboMood.sad, title: texts.noTimes, body: '');
    }
    final day = _day.clamp(0, slots.days.length - 1);
    final bold = BomboText.body.copyWith(fontWeight: FontWeight.w700);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(texts.minutes(slots.durationMin), textAlign: TextAlign.center),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              for (final (i, starts) in slots.days.indexed)
                BomboChoice(
                  selected: i == day,
                  onTap: () {
                    setState(() => _day = i);
                    widget.onChanged(null);
                  },
                  child: Text(texts.dayOf(starts.first), style: bold),
                ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final start in slots.days[day])
              BomboChoice(
                selected: start == widget.value,
                onTap: () => widget.onChanged(start),
                child: Text(clockOf(start), style: bold),
              ),
          ],
        ),
      ],
    );
  }
}

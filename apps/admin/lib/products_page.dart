import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'models.dart';
import 'parts.dart';
import 'services_page.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final language = Localizations.localeOf(context).languageCode;
    return AdminPage(
      title: texts.navProducts,
      actions: [
        ActionButton(
          texts.addProduct,
          icon: 'plus',
          main: true,
          onPressed: () => open<void>(context, const ProductForm()),
        ),
      ],
      children: [
        AsyncBody(
          ref.watch(allProductsProvider),
          onRetry: () => ref.invalidate(allProductsProvider),
          builder: (products) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (products.isEmpty) Text(texts.shopEmpty),
              CardGrid(
                children: [
                  for (final product in products)
                    BomboCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          MediaPicture(product.imageId, size: 72),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(
                                  product.name.of(language),
                                  style: BomboText.h3,
                                ),
                                Text(
                                  '${product.category} · ${texts.iqd(product.price)}',
                                  style: muted,
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Tag(
                                      '${texts.stock}: ${product.stock}',
                                      good: !product.isLow,
                                    ),
                                    if (product.active && product.isLow)
                                      Tag(texts.lowStock, warns: true),
                                    if (!product.active)
                                      Tag(texts.hidden, warns: true),
                                  ],
                                ),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ActionButton(
                                      texts.changeStock,
                                      icon: 'box',
                                      onPressed: () => open<void>(
                                        context,
                                        StockForm(product),
                                      ),
                                    ),
                                    ActionButton(
                                      texts.edit,
                                      icon: 'edit',
                                      onPressed: () => open<void>(
                                        context,
                                        ProductForm(product: product),
                                      ),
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
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ProductForm extends ConsumerStatefulWidget {
  const ProductForm({super.key, this.product});
  final ProductSetup? product;
  @override
  ConsumerState<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<ProductForm> {
  late final _was = widget.product;
  late final _name = Text3Edit(_was?.name);
  late final _description = Text3Edit(_was?.description);
  late final _category = TextEditingController(text: _was?.category);
  late final _price = numberOf(_was?.price);
  late final _lowStockAt = numberOf(_was?.lowStockAt ?? 3);
  late String? _image = _was?.imageId;
  late bool _active = _was?.active ?? true;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    for (final field in [_category, _price, _lowStockAt]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return EditPage(
      title: _was == null ? texts.addProduct : texts.editProduct,
      snapshot: () => {
        'name': _name.value,
        'description': _description.value,
        'category': _category.text,
        'price': numberIn(_price),
        'lowStockAt': numberIn(_lowStockAt),
        'imageId': _image,
        'active': _active,
      },
      onSave: (values) =>
          ref.read(apiProvider).save('products', _was?.id, values),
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
        BomboField(
          label: texts.category,
          controller: _category,
          error: problem('category'),
        ),
        NumberField(texts.priceIqd, _price, error: problem('price')),
        NumberField(
          texts.lowStockAt,
          _lowStockAt,
          error: problem('lowStockAt'),
        ),
        PicturesField(
          ids: [?_image],
          purpose: 'product',
          max: 1,
          onChanged: (ids) => setState(() => _image = ids.firstOrNull),
        ),
      ],
    );
  }
}

/// A delivery or a correction, with everything that moved before it.
class StockForm extends ConsumerStatefulWidget {
  const StockForm(this.product, {super.key});
  final ProductSetup product;
  @override
  ConsumerState<StockForm> createState() => _StockFormState();
}

class _StockFormState extends ConsumerState<StockForm> {
  final _delta = TextEditingController(), _reason = TextEditingController();
  final _key = RetryKey();
  bool _corrects = false;

  @override
  void dispose() {
    _delta.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), id = widget.product.id;
    final language = Localizations.localeOf(context).languageCode;
    return EditPage(
      title: widget.product.name.of(language),
      snapshot: () => {
        'delta': numberIn(_delta),
        if (_corrects) 'reason': _reason.text,
      },
      onSave: (values) =>
          ref.read(apiProvider).changeStock(id, values, _key.of(values)),
      fields: (problem) => [
        Text('${texts.stock}: ${widget.product.stock}', style: BomboText.h2),
        Choices(
          options: {false: texts.stockAdd, true: texts.stockCorrect},
          value: _corrects,
          onChanged: (value) => setState(() => _corrects = value),
        ),
        NumberField(
          _corrects ? texts.quantityCorrect : texts.quantity,
          _delta,
          error: problem('delta'),
        ),
        if (_corrects)
          BomboField(
            label: texts.reason,
            controller: _reason,
            error: problem('reason'),
          ),
        ExpansionTile(
          title: Text(texts.stockLog, style: BomboText.h3),
          expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AsyncBody(
              ref.watch(stockLogProvider(id)),
              onRetry: () => ref.invalidate(stockLogProvider(id)),
              builder: (moves) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  if (moves.isEmpty) Text(texts.nothingFound),
                  for (final move in moves)
                    Text(
                      [
                        '${move.delta > 0 ? '+' : ''}${move.delta}',
                        '${dateOf(move.at)} ${clockOf(move.at)}',
                        switch (move.kind) {
                          'restock' => texts.moveRestock,
                          'sale' => texts.moveSale,
                          'sale_return' => texts.moveReturn,
                          _ => texts.moveCorrection,
                        },
                        if (move.orderNumber case final number?)
                          texts.orderNumber(number),
                        ?move.reason,
                      ].join(' · '),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

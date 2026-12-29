import 'dart:math';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'order_screen.dart';

/// How many of each product, by id.
typedef Cart = Map<String, int>;

List<Map<String, Object>> cartLines(Cart cart) => [
  for (final MapEntry(:key, :value) in cart.entries)
    if (value > 0) {'id': key, 'quantity': value},
];

/// Outlives the shop's tab, so looking around does not empty it.
final cartProvider = Provider<Cart>((_) => {});

/// Forgets products the station no longer sells.
void keepSold(Cart cart, List<Product>? products) {
  if (products == null) return;
  final sold = {for (final product in products) product.id};
  cart.removeWhere((id, _) => !sold.contains(id));
}

class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});
  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  late final _cart = ref.read(cartProvider);

  Future<void> _review() async {
    if (!await ensureSignedIn(context, ref) || !mounted) return;
    final id = await Navigator.of(context).push(
      MaterialPageRoute<String>(builder: (_) => CheckoutScreen(cart: _cart)),
    );
    if (!mounted) return;
    ref.invalidate(productsProvider);
    if (id == null) return;
    setState(_cart.clear);
    await openOrder(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final products = ref.watch(productsProvider);
    keepSold(_cart, products.value);
    return FormPage(
      isTab: true,
      mood: BomboMood.happy,
      title: texts.tabShop,
      onRefresh: () => ref.refresh(productsProvider.future),
      bottom: cartLines(_cart).isEmpty
          ? null
          : BomboButton(
              label: texts.reviewOrder,
              icon: 'shop',
              onPressed: _review,
            ),
      children: [
        AsyncBody(
          products,
          onRetry: () => ref.invalidate(productsProvider),
          builder: (products) => products.isEmpty
              ? BomboMessage(
                  mood: BomboMood.look,
                  title: texts.shopEmpty,
                  body: '',
                )
              : ProductList(
                  products: products,
                  cart: _cart,
                  onChanged: (id, n) => setState(() => _cart[id] = n),
                ),
        ),
      ],
    );
  }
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

/// The API's price for the cart, and the confirmation. Closes with the order's id.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.cart});
  final Cart cart;
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen>
    with Submitting {
  final _key = RetryKey();
  late final _lines = cartLines(widget.cart);
  late Future<Bill> _bill = _quote();

  Future<Bill> _quote() => ref.read(apiProvider).quote({'products': _lines});

  Future<void> _confirm(Bill bill) async {
    final api = ref.read(apiProvider);
    final request = {'products': _lines, 'expectedTotal': bill.total};
    Order? order;
    final done = await submit(
      () async => order = await api.orderProducts(request, _key.of(request)),
    );
    if (!mounted) return;
    if (!done) return setState(() => _bill = _quote());
    ref.invalidate(ordersProvider);
    Navigator.of(context).pop(order!.id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return FormPage(
      mood: BomboMood.wink,
      title: texts.reviewOrder,
      children: [
        FutureBuilder(
          future: _bill,
          builder: (context, result) => AsyncBody<Bill>(
            switch (result) {
              AsyncSnapshot(:final error?) => AsyncError(
                error,
                StackTrace.empty,
              ),
              AsyncSnapshot(:final data?) => AsyncData(data),
              _ => const AsyncLoading(),
            },
            onRetry: () => setState(() => _bill = _quote()),
            builder: (bill) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                BomboCard(child: BillView(bill)),
                Text(texts.holdNote, textAlign: TextAlign.center),
                Text(texts.payAtStation, textAlign: TextAlign.center),
                if (anyProblem(texts.error) case final text?)
                  BomboProblem(text),
                BomboButton(
                  label: busy ? texts.loading : texts.confirmOrder,
                  onPressed: busy ? null : () => _confirm(bill),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

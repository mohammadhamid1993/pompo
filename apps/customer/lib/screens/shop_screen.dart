import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'order_screen.dart';

/// Outlives the shop's tab, so looking around does not empty it.
final cartProvider = Provider<Cart>((_) => {});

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
  int _attempt = 0;

  Future<void> _confirm(Bill bill, String? coupon) async {
    final api = ref.read(apiProvider);
    final request = {
      'products': _lines,
      'coupon': ?coupon,
      'expectedTotal': bill.total,
    };
    Order? order;
    final done = await submit(
      () async => order = await api.orderProducts(request, _key.of(request)),
    );
    if (!mounted) return;
    if (!done) return setState(() => _attempt++);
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
        LiveBill(
          basket: {'products': _lines},
          attempt: _attempt,
          quote: ref.read(apiProvider).quote,
          builder: (bill, coupon, {required settled}) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Text(texts.holdNote, textAlign: TextAlign.center),
              Text(texts.payAtStation, textAlign: TextAlign.center),
              if (anyProblem(texts.error) case final text?) BomboProblem(text),
              BomboButton(
                label: busy || !settled ? texts.loading : texts.confirmOrder,
                onPressed: busy || !settled
                    ? null
                    : () => _confirm(bill, coupon),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'booking_screen.dart';
import 'form_page.dart';
import 'order_screen.dart';

/// Bookings and product orders together, newest first.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppTexts.of(context);
    final signedIn = ref.watch(sessionProvider).value != null;
    return FormPage(
      isTab: true,
      mood: BomboMood.soapy,
      title: texts.tabOrders,
      onRefresh: signedIn ? () => ref.refresh(ordersProvider.future) : null,
      children: [
        if (!signedIn)
          const SignInPrompt()
        else
          AsyncBody(
            ref.watch(ordersProvider),
            onRetry: () => ref.invalidate(ordersProvider),
            builder: (list) => list.items.isEmpty
                ? BomboMessage(
                    mood: BomboMood.look,
                    title: texts.noOrders,
                    body: texts.noOrdersBody,
                    actionLabel: texts.bookWash,
                    onAction: () => openBooking(context, ref),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final order in list.items)
                        OrderCard(
                          order,
                          onTap: () => openOrder(context, order.id),
                        ),
                      if (list.nextCursor != null)
                        MoreButton(ref.read(ordersProvider.notifier).more),
                    ],
                  ),
          ),
      ],
    );
  }
}

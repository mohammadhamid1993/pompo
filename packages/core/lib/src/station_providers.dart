import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'session.dart';
import 'station.dart';

/// [services] is a comma-separated list, so equal choices share one answer.
typedef SlotQuery = ({String classCode, String services});

final slotsProvider = FutureProvider.autoDispose.family<Slots, SlotQuery>(
  (ref, query) => ref.watch(apiProvider).slots(query.classCode, query.services),
  retry: (_, _) => null,
);

final productsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ref.watch(apiProvider).products(),
  retry: (_, _) => null,
);

/// Everything below belongs to whoever is signed in, and goes with them.
void _forPerson(Ref ref) =>
    ref.watch(sessionProvider.select((session) => session.value?.id));

final garageProvider = FutureProvider.autoDispose<Garage>((ref) {
  _forPerson(ref);
  return ref.watch(apiProvider).garage();
}, retry: (_, _) => null);

final loyaltyProvider = FutureProvider.autoDispose<Loyalty>((ref) {
  _forPerson(ref);
  return ref.watch(apiProvider).loyalty();
}, retry: (_, _) => null);

final orderProvider = FutureProvider.autoDispose.family<Order, String>((
  ref,
  id,
) {
  _forPerson(ref);
  return ref.watch(apiProvider).order(id);
}, retry: (_, _) => null);

final ordersProvider =
    AsyncNotifierProvider.autoDispose<OrdersNotifier, OrderList>(
      OrdersNotifier.new,
      retry: (_, _) => null,
    );

class OrdersNotifier extends AsyncNotifier<OrderList> {
  @override
  Future<OrderList> build() {
    _forPerson(ref);
    return ref.watch(apiProvider).orders();
  }

  Future<void> more() async {
    final shown = state.value;
    if (shown?.nextCursor == null) return;
    final next = await ref.read(apiProvider).orders(shown!.nextCursor);
    if (!ref.mounted || !identical(state.value, shown)) return;
    state = AsyncData(
      OrderList([...shown.items, ...next.items], next.nextCursor),
    );
  }
}

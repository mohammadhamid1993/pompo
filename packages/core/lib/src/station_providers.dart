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
    AsyncNotifierProvider.autoDispose<OrdersNotifier, Paged<Order>>(
      OrdersNotifier.new,
      retry: (_, _) => null,
    );

/// A list that grows a page at a time.
abstract class PagedNotifier<T> extends AsyncNotifier<Paged<T>> {
  Future<Paged<T>> page(String? cursor);

  @override
  Future<Paged<T>> build() => page(null);

  Future<void> more() async {
    final shown = state.value;
    if (shown?.nextCursor == null) return;
    final next = await page(shown!.nextCursor);
    if (!ref.mounted || !identical(state.value, shown)) return;
    state = AsyncData(Paged([...shown.items, ...next.items], next.nextCursor));
  }
}

class OrdersNotifier extends PagedNotifier<Order> {
  @override
  Future<Paged<Order>> build() {
    _forPerson(ref);
    return super.build();
  }

  @override
  Future<Paged<Order>> page(String? cursor) =>
      ref.read(apiProvider).orders(cursor);
}

final messagesProvider =
    AsyncNotifierProvider.autoDispose<MessagesNotifier, Paged<Message>>(
      MessagesNotifier.new,
      retry: (_, _) => null,
    );

class MessagesNotifier extends PagedNotifier<Message> {
  /// How many are new, all pages counted.
  int unread = 0;

  @override
  Future<Paged<Message>> build() {
    _forPerson(ref);
    return super.build();
  }

  @override
  Future<Paged<Message>> page(String? cursor) async {
    final answer = await ref.read(apiProvider).messages(cursor);
    unread = answer.unread;
    return answer.page;
  }
}

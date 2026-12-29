import 'dart:async';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:bombo_shared/bombo_shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'form_page.dart';
import 'invoice_screen.dart';

Future<void> openOrder(BuildContext context, String id) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => OrderScreen(id)));

class OrderScreen extends ConsumerStatefulWidget {
  const OrderScreen(this.id, {super.key});
  final String id;
  static const refreshEvery = Duration(seconds: 30);
  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen>
    with Submitting, WidgetsBindingObserver {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(OrderScreen.refreshEvery, (_) => _refreshIfLive());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshIfLive();
  }

  /// The queue moves while someone is watching it, and only then.
  void _refreshIfLive() {
    final awake =
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.paused;
    final live = ref.read(orderProvider(widget.id)).value?.wash?.isLive;
    if (awake && (live ?? false)) ref.invalidate(orderProvider(widget.id));
  }

  Future<void> _cancel(Order order) async {
    final texts = AppTexts.of(context), api = ref.read(apiProvider);
    final sure = await askFirst(
      context,
      question: texts.cancelAsk,
      yes: order.wash == null ? texts.cancelOrder : texts.cancelBooking,
      no: texts.keepIt,
    );
    if (!sure || !mounted) return;
    await submit(() => api.cancelOrder(order.id));
    if (!mounted) return;
    // Also after a refusal: the wash may have started meanwhile.
    ref
      ..invalidate(orderProvider(order.id))
      ..invalidate(ordersProvider)
      ..invalidate(loyaltyProvider)
      ..invalidate(productsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final value = ref.watch(orderProvider(widget.id));
    final order = value.value;
    return FormPage(
      mood: order == null ? BomboMood.look : lookOf(order, texts).$1,
      title: order == null ? texts.loading : titleOf(order, texts),
      onRefresh: () => ref.refresh(orderProvider(widget.id).future),
      children: [
        AsyncBody(
          value,
          onRetry: () => ref.invalidate(orderProvider(widget.id)),
          builder: (order) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              _Status(order),
              BomboCard(child: BillView(order.bill)),
              if (order.wash case final wash? when wash.photoIds.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final id in wash.photoIds)
                      MediaPicture(id, size: 88, icon: 'camera'),
                  ],
                ),
              if (order.status == OrderStatus.open)
                Text(
                  order.wash == null ? texts.holdNote : texts.payAtStation,
                  textAlign: TextAlign.center,
                ),
              if (order.wash?.status == WashStatus.completed) _Review(order),
              if (order.invoice case final invoice?)
                BomboButton(
                  label: texts.invoice,
                  icon: 'document',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => InvoiceScreen(invoice),
                    ),
                  ),
                ),
              if (anyProblem(texts.error) case final text?) BomboProblem(text),
              if (order.canCancel)
                TextButton(
                  onPressed: busy ? null : () => _cancel(order),
                  child: Text(
                    order.wash == null
                        ? texts.cancelOrder
                        : texts.cancelBooking,
                    style: const TextStyle(color: BomboColors.bomboDark),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status(this.order);
  final Order order;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    final wash = order.wash;
    final waiting = wash?.status == WashStatus.waiting;
    // Only today's line says anything: cars ahead on another day come and go.
    final today =
        wash != null &&
        dateOf(wash.start) ==
            dateOf(DateTime.now().millisecondsSinceEpoch ~/ 1000);
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(lookOf(order, texts).$2, style: BomboText.h2),
          if (wash != null) ...[
            Text('${wash.make} ${wash.model} · ${wash.plate}'),
            Text(
              '${texts.dayOf(wash.start)} · ${clockOf(wash.start)}',
              style: BomboText.h3,
            ),
            if (wash.noShow) Text(texts.noShowBody),
            if (waiting && wash.lateMoves > 0)
              Text(texts.movedLate)
            else if (waiting && (wash.start - wash.promisedStart).abs() >= 300)
              Text(texts.timeShifted(clockOf(wash.promisedStart))),
            if (waiting && today)
              Text(
                wash.ahead == 0
                    ? texts.yourTurnNext
                    : texts.carsAhead(wash.ahead),
                style: BomboText.h3.copyWith(color: BomboColors.deep),
              ),
          ],
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars(this.stars, {this.onChanged});
  final int stars;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var n = 1; n <= 5; n++)
          Flexible(
            child: IconButton(
              onPressed: onChanged == null ? null : () => onChanged!(n),
              tooltip: texts.starsCount(n),
              icon: Icon(
                n <= stars ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 36,
                color: n <= stars ? BomboColors.sponge : BomboColors.inkSoft,
              ),
            ),
          ),
      ],
    );
  }
}

class _Review extends ConsumerStatefulWidget {
  const _Review(this.order);
  final Order order;
  @override
  ConsumerState<_Review> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<_Review> with Submitting {
  final _comment = TextEditingController();
  int _stars = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final api = ref.read(apiProvider), id = widget.order.id;
    if (await submit(() => api.review(id, _stars, _comment.text))) {
      ref.invalidate(orderProvider(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context), wash = widget.order.wash!;
    if (wash.stars case final stars?) {
      return BomboCard(
        child: Column(
          children: [
            Text(texts.yourReview, style: BomboText.h3),
            _Stars(stars),
            if (wash.comment case final comment?)
              Text(comment, textAlign: TextAlign.center),
          ],
        ),
      );
    }
    return BomboCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            texts.rateWash,
            style: BomboText.h3,
            textAlign: TextAlign.center,
          ),
          _Stars(_stars, onChanged: (n) => setState(() => _stars = n)),
          if (_stars > 0) ...[
            BomboField(
              label: texts.reviewComment,
              controller: _comment,
              onSubmitted: _send,
            ),
            if (anyProblem(texts.error) case final text?) BomboProblem(text),
            BomboButton(
              label: busy ? texts.loading : texts.sendReview,
              onPressed: busy ? null : _send,
            ),
          ],
        ],
      ),
    );
  }
}

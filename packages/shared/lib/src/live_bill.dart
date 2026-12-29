import 'dart:convert';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'basics.dart';
import 'orders.dart';

/// The API's price for [basket], asked again whenever the basket or [attempt]
/// changes, with a place for a coupon. [builder] adds what comes under it.
class LiveBill extends StatefulWidget {
  const LiveBill({
    super.key,
    required this.basket,
    required this.quote,
    required this.builder,
    this.attempt = 0,
  });
  final Map<String, Object?> basket;
  final Future<Bill> Function(Map<String, Object?> basket) quote;
  final int attempt;

  /// [settled] is false while a newer price is on its way.
  final Widget Function(Bill bill, String? coupon, {required bool settled})
  builder;
  @override
  State<LiveBill> createState() => _LiveBillState();
}

class _LiveBillState extends State<LiveBill> {
  final _code = TextEditingController();
  String? _coupon, _refused;
  Bill? _bill;
  Object? _error;
  bool _settled = false;
  int _asked = 0;

  @override
  void initState() {
    super.initState();
    _price();
  }

  @override
  void didUpdateWidget(LiveBill old) {
    super.didUpdateWidget(old);
    if (old.attempt != widget.attempt ||
        jsonEncode(old.basket) != jsonEncode(widget.basket)) {
      _price();
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _price() async {
    final turn = ++_asked, coupon = _coupon;
    _settled = false;
    _error = null;
    try {
      final bill = await widget.quote({...widget.basket, 'coupon': ?coupon});
      if (!mounted || turn != _asked) return;
      setState(() {
        _bill = bill;
        _settled = true;
      });
    } on ApiException catch (error) {
      if (!mounted || turn != _asked) return;
      if (error.field == 'coupon' && coupon != null) {
        // The order goes on without it, and the person is told why.
        setState(() {
          _coupon = null;
          _refused = error.code;
        });
        return _price();
      }
      setState(() {
        _bill = null;
        _error = error;
      });
    }
  }

  void _apply(String? code) {
    setState(() {
      _coupon = code == null || code.trim().isEmpty ? null : code.trim();
      _refused = null;
    });
    _price();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return AsyncBody<Bill>(
      switch ((_error, _bill)) {
        (final error?, _) => AsyncError(error, StackTrace.empty),
        (_, final bill?) => AsyncData(bill),
        _ => const AsyncLoading(),
      },
      onRetry: () => setState(_price),
      builder: (bill) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (_coupon case final coupon?)
            BomboCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                spacing: 12,
                children: [
                  const BomboIcon('tag', color: BomboColors.berry),
                  Expanded(
                    child: Text(coupon.toUpperCase(), style: BomboText.h3),
                  ),
                  IconButton(
                    onPressed: () => _apply(null),
                    tooltip: texts.remove,
                    icon: const BomboIcon('close', size: 20),
                  ),
                ],
              ),
            )
          else
            BomboField(
              label: texts.coupon,
              controller: _code,
              error: switch (_refused) {
                final code? => texts.error(code),
                _ => null,
              },
              suffix: TextButton(
                onPressed: () => _apply(_code.text),
                child: Text(texts.apply),
              ),
              onSubmitted: () => _apply(_code.text),
            ),
          BomboCard(child: BillView(bill)),
          widget.builder(bill, _coupon, settled: _settled),
        ],
      ),
    );
  }
}

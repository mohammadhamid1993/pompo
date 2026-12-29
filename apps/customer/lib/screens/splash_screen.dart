import 'dart:async';

import 'package:bombo_core/bombo_core.dart';
import 'package:bombo_design/bombo_design.dart';
import 'package:bombo_l10n/bombo_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shows Bombo briefly while the catalog starts loading behind it.
class SplashGate extends ConsumerStatefulWidget {
  const SplashGate({super.key, required this.child});
  final Widget child;
  static const duration = Duration(milliseconds: 1200);
  @override
  ConsumerState<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends ConsumerState<SplashGate> {
  bool _done = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    ref.read(catalogProvider.future).ignore();
    _timer = Timer(SplashGate.duration, () => setState(() => _done = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 250),
    child: _done ? widget.child : const _Splash(),
  );
}

class _Splash extends StatelessWidget {
  const _Splash();
  @override
  Widget build(BuildContext context) {
    final texts = AppTexts.of(context);
    return Scaffold(
      backgroundColor: BomboColors.pool,
      body: Stack(
        children: [
          const Positioned.fill(
            child: Bubbles([
              (.15, .17, 34), (.82, .13, 22), (.87, .28, 46), (.1, .36, 18), //
              (.77, .66, 26), (.15, .62, 40), (.51, .1, 16),
            ]),
          ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Bombo(BomboMood.soapy, size: 260),
                  const SizedBox(height: 12),
                  Text(
                    texts.appName,
                    style: BomboText.h1.copyWith(
                      fontSize: 60,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    texts.slogan,
                    style: BomboText.h3.copyWith(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: FoamEdge(height: 80, color: Colors.white, seed: 2),
          ),
        ],
      ),
    );
  }
}

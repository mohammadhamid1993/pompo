import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

const _package = 'bombo_design';

/// Bombo's mood tells the state: dirty waits, soapy is being washed, shiny is
/// done, sad means cancelled or offline, look means nothing here.
enum BomboMood { happy, wink, dirty, soapy, shiny, look, sad }

class Bombo extends StatelessWidget {
  const Bombo(this.mood, {super.key, this.size = 200});
  final BomboMood mood;
  final double size;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/bombo/${mood.name}.svg',
    package: _package,
    width: size,
    excludeFromSemantics: true,
  );
}

class VehiclePicture extends StatelessWidget {
  const VehiclePicture(this.classCode, {super.key, this.width = 78});
  final String classCode;
  final double width;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/cars/$classCode.svg',
    package: _package,
    width: width,
    excludeFromSemantics: true,
  );
}

class BomboIcon extends StatelessWidget {
  const BomboIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.color = BomboColors.ink,
  });
  final String name;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/icons/$name.svg',
    package: _package,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}

/// Soap bubbles scattered over a blue area. Positions are fractions of it.
class Bubbles extends StatelessWidget {
  const Bubbles(this.bubbles, {super.key});
  final List<(double x, double y, double radius)> bubbles;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BubblesPainter(bubbles), size: Size.infinite);
}

class _BubblesPainter extends CustomPainter {
  const _BubblesPainter(this.bubbles);
  final List<(double, double, double)> bubbles;
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0x47FFFFFF);
    final rim = Paint()
      ..color = const Color(0x99FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (x, y, r) in bubbles) {
      final center = Offset(x * size.width, y * size.height);
      canvas
        ..drawCircle(center, r, fill)
        ..drawCircle(center, r, rim)
        ..drawArc(
          Rect.fromCircle(center: center, radius: r * .62),
          3.4,
          1,
          false,
          Paint()
            ..color = const Color(0xF2FFFFFF)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = r * .16,
        );
    }
  }

  @override
  bool shouldRepaint(_BubblesPainter old) => old.bubbles != bubbles;
}

/// The row of foam puffs where a blue area meets the page.
class FoamEdge extends StatelessWidget {
  const FoamEdge({
    super.key,
    this.height = 36,
    this.color = BomboColors.foam,
    this.seed = 1,
  });
  final double height;
  final Color color;
  final int seed;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      painter: _FoamPainter(color, seed),
      size: Size(double.infinity, height),
    ),
  );
}

class _FoamPainter extends CustomPainter {
  const _FoamPainter(this.color, this.seed);
  final Color color;
  final int seed;
  static const _radii = [26, 34, 22, 40, 28, 36, 24, 31];
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    canvas.drawRect(
      Rect.fromLTRB(0, size.height - 6, size.width, size.height),
      paint,
    );
    var x = -10.0;
    for (var i = seed; x < size.width + 20; i++) {
      final r = _radii[i % _radii.length] * size.height / 44;
      canvas.drawCircle(
        Offset(x + r * .8, size.height + (i % 3) * 2),
        r,
        paint,
      );
      x += r * 1.35;
    }
  }

  @override
  bool shouldRepaint(_FoamPainter old) =>
      old.color != color || old.seed != seed;
}

/// A blue pool with bubbles that ends in foam. The blue stops just above the
/// lower edge, so no seam shows between the foam and the page below.
class PoolHeader extends StatelessWidget {
  const PoolHeader({super.key, required this.bubbles, required this.child});
  final List<(double x, double y, double radius)> bubbles;
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(
        bottom: 4,
        child: ColoredBox(color: BomboColors.pool),
      ),
      Positioned.fill(child: Bubbles(bubbles)),
      SafeArea(bottom: false, child: child),
      const Positioned(left: 0, right: 0, bottom: 0, child: FoamEdge()),
    ],
  );
}

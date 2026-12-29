import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'theme.dart';

/// The yellow sponge button. It sinks onto its shadow when pressed.
class BomboButton extends StatefulWidget {
  const BomboButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final String? icon;
  final VoidCallback onPressed;
  @override
  State<BomboButton> createState() => _BomboButtonState();
}

class _BomboButtonState extends State<BomboButton> {
  static const _depth = 5.0;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(27));
    return Padding(
      padding: const EdgeInsets.only(bottom: _depth),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _down ? _depth - 1 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: BomboColors.spongeDark,
              offset: Offset(0, _down ? 1 : _depth),
            ),
          ],
        ),
        child: Material(
          color: BomboColors.sponge,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onPressed,
            onHighlightChanged: (down) => setState(() => _down = down),
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.icon case final icon?) ...[
                    BomboIcon(icon, size: 22),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      style: BomboText.button,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BomboCard extends StatelessWidget {
  const BomboCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: BomboColors.line, width: 1.5),
    ),
    child: child,
  );
}

/// A white box that turns blue when chosen. Used for languages and car sizes.
class BomboChoice extends StatelessWidget {
  const BomboChoice({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  });
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? BomboColors.sky : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: selected ? BomboColors.deep : BomboColors.line,
          width: selected ? 2.5 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    ),
  );
}

class BomboRoundButton extends StatelessWidget {
  const BomboRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final String icon, tooltip;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: BomboIcon(icon, size: 22),
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      fixedSize: const Size(44, 44),
    ),
  );
}

/// A full message with Bombo: offline, failed, or nothing here.
class BomboMessage extends StatelessWidget {
  const BomboMessage({
    super.key,
    required this.mood,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });
  final BomboMood mood;
  final String title, body;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Bombo(mood, size: 180),
      const SizedBox(height: 12),
      Text(title, style: BomboText.h2, textAlign: TextAlign.center),
      const SizedBox(height: 4),
      Text(
        body,
        style: BomboText.body.copyWith(color: BomboColors.inkSoft),
        textAlign: TextAlign.center,
      ),
      if (onAction case final action?) ...[
        const SizedBox(height: 20),
        SizedBox(
          width: 260,
          child: BomboButton(label: actionLabel!, onPressed: action),
        ),
      ],
    ],
  );
}

/// The icon and tint of a wash service. An unknown icon gets the drop.
class ServiceBadge extends StatelessWidget {
  const ServiceBadge(this.icon, {super.key, this.size = 52});
  final String icon;
  final double size;
  static const _looks = {
    'car': (BomboColors.sky, BomboColors.deep),
    'seat': (BomboColors.pinkPale, BomboColors.berry),
    'drop': (BomboColors.spongePale, BomboColors.brown),
    'engine': (BomboColors.bomboPale, BomboColors.bomboDark),
    'star': (BomboColors.mintPale, BomboColors.mintDark),
    'shield': (BomboColors.sky, BomboColors.deep),
  };
  @override
  Widget build(BuildContext context) {
    final known = _looks.containsKey(icon) ? icon : 'drop';
    final (background, foreground) = _looks[known]!;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * .36),
      ),
      child: BomboIcon(known, size: size * .54, color: foreground),
    );
  }
}

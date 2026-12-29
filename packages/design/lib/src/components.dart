import 'package:material_ui/material_ui.dart';

import 'art.dart';
import 'theme.dart';

/// The yellow sponge button. It sinks onto its shadow when pressed. Without
/// [onPressed] it is faded and does nothing.
class BomboButton extends StatefulWidget {
  const BomboButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  @override
  State<BomboButton> createState() => _BomboButtonState();
}

class _BomboButtonState extends State<BomboButton> {
  static const _depth = 5.0;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(27));
    final button = Padding(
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
    if (widget.onPressed != null) return button;
    return Semantics(
      enabled: false,
      child: Opacity(opacity: .55, child: button),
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

  /// Null when there is nothing to press.
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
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

/// The top of a page: Bombo and a title, and a way back unless it is a tab.
class BomboPageHeader extends StatelessWidget {
  const BomboPageHeader({
    super.key,
    required this.mood,
    required this.title,
    this.backLabel,
  });
  final BomboMood mood;
  final String title;
  final String? backLabel;
  @override
  Widget build(BuildContext context) => PoolHeader(
    bubbles: const [(.88, .3, 22), (.8, .62, 10), (.12, .66, 16)],
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 44),
      child: Column(
        children: [
          if (backLabel case final label?)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: BomboRoundButton(
                // "back" is drawn for right to left, "fwd" is its mirror image.
                icon: Directionality.of(context) == TextDirection.rtl
                    ? 'back'
                    : 'fwd',
                tooltip: label,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          Bombo(mood, size: 130),
          // Full width, so the water reaches both sides without a back button.
          const SizedBox(width: double.infinity),
          Text(
            title,
            style: BomboText.h1.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

/// Minus, a number, plus.
class BomboStepper extends StatelessWidget {
  const BomboStepper({
    super.key,
    required this.value,
    required this.max,
    required this.onChanged,
    required this.addLabel,
    required this.removeLabel,
  });
  final int value, max;
  final ValueChanged<int> onChanged;
  final String addLabel, removeLabel;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        onPressed: value > 0 ? () => onChanged(value - 1) : null,
        tooltip: removeLabel,
        icon: BomboIcon(
          'minus',
          color: value > 0 ? BomboColors.deep : BomboColors.line,
        ),
      ),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 24),
        child: Text('$value', style: BomboText.h3, textAlign: TextAlign.center),
      ),
      IconButton(
        onPressed: value < max ? () => onChanged(value + 1) : null,
        tooltip: addLabel,
        icon: BomboIcon(
          'plus',
          color: value < max ? BomboColors.deep : BomboColors.line,
        ),
      ),
    ],
  );
}

/// What went wrong with a whole form, above its button.
class BomboProblem extends StatelessWidget {
  const BomboProblem(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: BomboColors.bomboPale,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text, style: BomboText.body),
    ),
  );
}

/// A labelled input. [error] appears under it and turns it red.
class BomboField extends StatelessWidget {
  const BomboField({
    super.key,
    required this.label,
    required this.controller,
    this.error,
    this.hint,
    this.keyboardType,
    this.autofillHints,
    this.leftToRight = false,
    this.obscure = false,
    this.suffix,
    this.onSubmitted,
    this.lines = 1,
  });
  final String label;
  final TextEditingController controller;
  final String? error, hint;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;

  /// Phone numbers and codes read left to right in every language.
  final bool leftToRight;
  final bool obscure;
  final Widget? suffix;
  final int lines;

  /// Given to the last field of a form only; the others move to the next one.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      textDirection: leftToRight ? TextDirection.ltr : null,
      textAlign: leftToRight && Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      obscureText: obscure,
      minLines: lines,
      maxLines: lines,
      autocorrect: false,
      enableSuggestions: !obscure,
      textInputAction: onSubmitted == null
          ? TextInputAction.next
          : TextInputAction.done,
      onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      style: BomboText.body,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: BomboText.body.copyWith(color: BomboColors.inkSoft),
        helperText: hint,
        helperStyle: BomboText.small.copyWith(color: BomboColors.inkSoft),
        helperMaxLines: 3,
        errorText: error,
        errorStyle: BomboText.small.copyWith(color: BomboColors.bomboDark),
        errorMaxLines: 3,
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        enabledBorder: border(BomboColors.line, 1.5),
        focusedBorder: border(BomboColors.deep, 2.5),
        errorBorder: border(BomboColors.bomboDark, 1.5),
        focusedErrorBorder: border(BomboColors.bomboDark, 2.5),
      ),
    );
  }
}

/// A password that can be shown while typing it.
class BomboPasswordField extends StatefulWidget {
  const BomboPasswordField({
    super.key,
    required this.label,
    required this.controller,
    required this.showLabel,
    required this.hideLabel,
    this.isNew = false,
    this.error,
    this.hint,
    this.onSubmitted,
  });
  final String label, showLabel, hideLabel;
  final TextEditingController controller;
  final bool isNew;
  final String? error, hint;
  final VoidCallback? onSubmitted;
  @override
  State<BomboPasswordField> createState() => _BomboPasswordFieldState();
}

class _BomboPasswordFieldState extends State<BomboPasswordField> {
  bool _shown = false;
  @override
  Widget build(BuildContext context) => BomboField(
    label: widget.label,
    controller: widget.controller,
    error: widget.error,
    hint: widget.hint,
    obscure: !_shown,
    keyboardType: TextInputType.visiblePassword,
    autofillHints: [
      widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
    ],
    onSubmitted: widget.onSubmitted,
    suffix: IconButton(
      onPressed: () => setState(() => _shown = !_shown),
      tooltip: _shown ? widget.hideLabel : widget.showLabel,
      icon: Icon(
        _shown ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: BomboColors.inkSoft,
      ),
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

  /// The ones there are.
  static Iterable<String> get icons => _looks.keys;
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

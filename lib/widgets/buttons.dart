import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';
import '../theme/type.dart';

/// The main purple pill button.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => PillButton(
    onPressed: onPressed,
    color: Brand.purple500,
    pressedColor: Brand.purple600,
    disabledColor: Brand.grey100,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: HootText.actionLG.on(onPressed == null ? Brand.grey400 : Brand.white),
    ),
  );
}

/// A full-width pill with a solid pressed color, as in the design.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.onPressed,
    required this.color,
    required this.pressedColor,
    required this.child,
    this.disabledColor,
    this.border = BorderSide.none,
    this.height = 60,
  });

  final VoidCallback? onPressed;
  final Color color;
  final Color pressedColor;
  final Color? disabledColor;
  final BorderSide border;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24, vertical: 8)),
      shape: WidgetStatePropertyAll(StadiumBorder(side: border)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? disabledColor ?? color
            : states.contains(WidgetState.pressed)
            ? pressedColor
            : color,
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
    ),
    child: child,
  );
}

/// A text-only action such as "Skip" or "Back to alarm".
class QuietButton extends StatelessWidget {
  const QuietButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.color = Brand.purple600,
    this.style,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final TextStyle? style;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: const Size(44, 44),
      padding: padding,
      shape: const StadiumBorder(),
    ),
    child: Text(label, style: (style ?? HootText.actionLG).on(color)),
  );
}

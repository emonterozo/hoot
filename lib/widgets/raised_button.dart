import 'package:material_ui/material_ui.dart';

class RaisedButton extends StatefulWidget {
  const RaisedButton({
    super.key,
    required this.onPressed,
    required this.color,
    required this.edgeColor,
    required this.child,
    this.height = 68,
    this.depth = 8,
  });

  final VoidCallback onPressed;
  final Color color;
  final Color edgeColor;
  final Widget child;

  final double height;

  final double depth;

  @override
  State<RaisedButton> createState() => _RaisedButtonState();
}

class _RaisedButtonState extends State<RaisedButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: widget.onPressed,
      onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
      customBorder: const StadiumBorder(),
      splashFactory: NoSplash.splashFactory,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      child: Stack(
        children: [
          Positioned.fill(
            top: widget.depth,
            child: DecoratedBox(
              decoration: ShapeDecoration(color: widget.edgeColor, shape: const StadiumBorder()),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: widget.depth),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 80),
              transform: Matrix4.translationValues(0, _pressed ? widget.depth - 2 : 0, 0),
              constraints: BoxConstraints(minHeight: widget.height),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              decoration: ShapeDecoration(color: widget.color, shape: const StadiumBorder()),
              child: Center(heightFactor: 1, child: widget.child),
            ),
          ),
        ],
      ),
    ),
  );
}

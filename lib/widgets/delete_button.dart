import 'dart:async';

import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/buttons.dart';
import 'package:material_ui/material_ui.dart';

/// A light red pill to go under the main purple button.
///
/// The first tap turns it solid red and asks for a second one, so a sleepy tap
/// can't delete anything. It goes back to normal after 3 seconds.
class DeleteButton extends StatefulWidget {
  const DeleteButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  State<DeleteButton> createState() => _DeleteButtonState();
}

class _DeleteButtonState extends State<DeleteButton> {
  Timer? _reset;

  bool get _asking => _reset != null;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  void _onPressed() {
    if (_asking) {
      _stopAsking();
      widget.onPressed();
    } else {
      setState(() => _reset = Timer(const Duration(seconds: 3), _stopAsking));
    }
  }

  void _stopAsking() {
    _reset?.cancel();
    setState(() => _reset = null);
  }

  @override
  Widget build(BuildContext context) => PillButton(
    onPressed: _onPressed,
    height: 48,
    color: _asking ? Brand.red600 : Brand.red50,
    pressedColor: _asking ? Brand.red700 : Brand.red100,
    child: Semantics(
      liveRegion: _asking,
      child: Text(
        _asking ? 'Tap again to delete' : widget.label,
        textAlign: TextAlign.center,
        style: HootText.actionLG.on(_asking ? Brand.white : Brand.red700),
      ),
    ),
  );
}

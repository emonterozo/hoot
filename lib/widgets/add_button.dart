import 'package:hoot/theme/brand.dart';
import 'package:material_ui/material_ui.dart';

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    onPressed: onPressed,
    tooltip: 'Add alarm',
    backgroundColor: Brand.purple500,
    foregroundColor: Brand.white,
    elevation: 0,
    focusElevation: 0,
    hoverElevation: 0,
    highlightElevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    child: const Icon(Icons.add_rounded, size: 36),
  );
}

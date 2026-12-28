import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';
import '../theme/type.dart';
import 'art.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.art = HootArt.emptyState,
    this.artWidth = 354,
  });

  final String title;
  final String message;
  final HootArt art;
  final double artWidth;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Art(art, width: artWidth),
        const SizedBox(height: 8),
        Text(title, textAlign: TextAlign.center, style: HootText.headingMD),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: HootText.bodyMD.on(Brand.grey500),
          ),
        ),
      ],
    ),
  );
}

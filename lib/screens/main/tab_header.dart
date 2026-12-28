import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../theme/type.dart';
import '../../widgets/art.dart';

class TabHeader extends StatelessWidget {
  const TabHeader(this.title, {super.key, this.owl = HootArt.owlThinking});

  final String title;
  final HootArt owl;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: top + 112,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
        child: LayoutBuilder(
          builder: (context, box) => ColoredBox(
            color: Brand.purple500,
            child: Stack(
              children: [
                for (final (radius, color) in [(92.0, Brand.purple400), (66.0, Brand.purple300)])
                  Ring(center: Offset(box.maxWidth - 96, top + 84), radius: radius, color: color),
                Positioned(right: 26, top: top + 12, child: Art(owl, width: 140)),
                Positioned(
                  left: 24,
                  right: 176,
                  bottom: 28,
                  child: Semantics(
                    header: true,
                    child: Text(title, style: HootText.headingTitle.on(Brand.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

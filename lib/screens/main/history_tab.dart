import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [TabHeader('History', owl: HootArt.owlAsleep)]);
  }
}

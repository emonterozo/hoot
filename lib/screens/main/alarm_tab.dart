import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';

class AlarmTab extends StatelessWidget {
  const AlarmTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [TabHeader('Alarms', subtitle: '', owl: HootArt.owlAsleep)],
    );
  }
}

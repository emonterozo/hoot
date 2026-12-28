import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [TabHeader('Settings', subtitle: '', owl: HootArt.owlAsleep)],
    );
  }
}

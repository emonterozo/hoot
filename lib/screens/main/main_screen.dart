import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../theme/type.dart';
import '../../widgets/art.dart';
import 'alarm_tab.dart';
import 'history_tab.dart';
import 'home_tab.dart';
import 'settings_tab.dart';

enum HootTab {
  home('Home', HootArt.iconHome),
  alarm('Alarm', HootArt.iconAlarm),
  history('History', HootArt.iconHistory),
  settings('Settings', HootArt.iconSettings);

  const HootTab(this.label, this.icon);
  final String label;
  final HootArt icon;
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainShellState();
}

class _MainShellState extends State<MainScreen> {
  var _tab = HootTab.home;

  void _open(HootTab tab) {
    FocusScope.of(context).unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _tab == HootTab.home,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) _open(HootTab.home);
    },
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: lightStatusBar,
      child: Scaffold(
        backgroundColor: Brand.white,
        extendBody: true,
        body: IndexedStack(
          index: _tab.index,
          children: [
            HomeTab(onSeeAll: () => _open(HootTab.history)),
            const AlarmTab(),
            const HistoryTab(),
            const SettingsTab(),
          ],
        ),
        bottomNavigationBar: _NavBar(current: _tab, onSelect: _open),
      ),
    ),
  );
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.current, required this.onSelect});

  final HootTab current;
  final ValueChanged<HootTab> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(12, 8, 12, max(MediaQuery.paddingOf(context).bottom - 2, 8)),
    decoration: BoxDecoration(
      color: Brand.white,
      border: Border.all(color: Brand.purple100, width: 2),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
    ),
    child: MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(children: [for (final tab in HootTab.values) Expanded(child: _item(tab))]),
    ),
  );

  Widget _item(HootTab tab) {
    final selected = tab == current;
    return Semantics(
      button: true,
      selected: selected,
      child: InkResponse(
        onTap: () => onSelect(tab),
        radius: 35,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 68,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Brand.purple500 : Brand.purple500.withValues(alpha: 0),
                borderRadius: BorderRadius.circular(19),
              ),
              child: Art(tab.icon, width: 28, color: selected ? Brand.white : Brand.purple900),
            ),
            Text(
              tab.label,
              style: HootText.labelMD.on(selected ? Brand.purple600 : Brand.purple900),
            ),
          ],
        ),
      ),
    );
  }
}

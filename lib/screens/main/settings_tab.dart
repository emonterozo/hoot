import 'dart:math';

import 'package:flutter/services.dart';
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/screens/main/about_screen.dart';
import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  AppDatabase get database => context.read<AppDatabase>();
  static const _privacyUrl = 'https://emonterozo.github.io/hoot/privacy_policy.html';
  var _name = '';
  var _hootSound = true;
  var _challenge = true;
  String? _version;

  Future<void> _setName(String name) async {
    setState(() => _name = name);
    await database.userSettingsDao.setName(name);
  }

  Future<void> _setHootSound(bool isOn) async {
    final scheduler = context.read<AlarmScheduler>();
    setState(() => _hootSound = isOn);
    await database.userSettingsDao.setEnableSound(isOn);
    await scheduler.updateSound();
  }

  Future<void> _setChallenge(bool isOn) async {
    setState(() => _challenge = isOn);
    await database.userSettingsDao.setEnableChallenge(isOn);
  }

  Future<void> _openPrivacy() async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(_privacyUrl));
    } on PlatformException {
      // Handled below, the same as having no browser.
    }
    if (opened) return;
    messenger.showSnackBar(const SnackBar(content: Text("Couldn't open the privacy policy.")));
  }

  void _openAbout() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const AboutScreen()));
  }

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    _initialize();
  }

  Future<void> _initialize() async {
    final settings = await database.userSettingsDao.getSettings();
    if (!mounted) return;
    setState(() {
      _name = settings!.name;
      _hootSound = settings.enableSound;
      _challenge = settings.enableChallenge;
    });

    // Loaded last, so the saved settings never wait for it.
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const TabHeader('Settings', subtitle: 'Set HOOT up your way', owl: HootArt.owlOneEyeOpen),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              // Keeps the art at the bottom, right above the tab bar.
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_options(), const _NightArt()],
              ),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _options() => Padding(
    padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NameCard(name: _name, onSaved: _setName),
        const SizedBox(height: 20),
        Semantics(header: true, child: Text('Alarm', style: HootText.headingMD)),
        const SizedBox(height: 10),
        _Card(
          children: [
            _ToggleRow(
              icon: HootArt.iconSound,
              title: 'HOOT alarm sound',
              subtitle: _hootSound ? 'Plays the HOOT alarm' : "Plays your phone's alarm",
              value: _hootSound,
              onChanged: _setHootSound,
            ),
            _ToggleRow(
              icon: HootArt.challengeMath,
              title: 'Enable challenge',
              subtitle: _challenge
                  ? 'Finish one to stop the alarm'
                  : 'Stop ends the alarm right away',
              value: _challenge,
              onChanged: _setChallenge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _Card(
          children: [
            _LinkRow(icon: HootArt.iconPrivacy, title: 'Privacy', onTap: _openPrivacy),
            _LinkRow(icon: HootArt.iconAbout, title: 'About', onTap: _openAbout),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          _version == null ? '' : 'version $_version',
          textAlign: TextAlign.center,
          style: HootText.labelMD.on(Brand.grey500),
        ),
      ],
    ),
  );
}

final _titleStyle = HootText.labelMD.copyWith(fontSize: 16, height: 22 / 16);

class _NameCard extends StatefulWidget {
  const _NameCard({required this.name, required this.onSaved});

  final String name;
  final ValueChanged<String> onSaved;

  @override
  State<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends State<_NameCard> {
  final _controller = TextEditingController();
  late final _focus = FocusNode()..addListener(_onFocusChange);
  var _editing = false;

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _edit() {
    _controller.text = widget.name;
    setState(() => _editing = true);
  }

  void _onFocusChange() {
    if (_focus.hasFocus) return;
    setState(() => _editing = false);
    final name = _controller.text.trim();
    if (name != widget.name) widget.onSaved(name);
  }

  @override
  Widget build(BuildContext context) => TextFieldTapRegion(
    child: Material(
      color: _editing ? Brand.white : Brand.purple50,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: _editing ? const BorderSide(color: Brand.purple500, width: 2) : BorderSide.none,
      ),
      child: Semantics(
        button: !_editing,
        child: InkWell(
          onTap: _editing ? null : _edit,
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          child: _RowLayout(
            icon: HootArt.iconUser,
            iconColor: _editing ? Brand.purple50 : Brand.white,
            trailing: _editing
                ? IconButton(
                    onPressed: _focus.unfocus,
                    tooltip: 'Save name',
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints.tight(const Size.square(44)),
                    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    icon: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Brand.purple500,
                      child: Art.icon(HootArt.iconCheck, color: Brand.white),
                    ),
                  )
                : const Art.icon(HootArt.iconEdit, color: Brand.purple600),
            child: _editing || widget.name.isNotEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Your name', style: HootText.labelSM.on(Brand.grey500)),
                      if (_editing)
                        _textField()
                      else
                        Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HootText.headingMD,
                        ),
                    ],
                  )
                : const _TitleAndSubtitle('Add your name', 'Optional, just to greet you'),
          ),
        ),
      ),
    ),
  );

  Widget _textField() => TextField(
    controller: _controller,
    focusNode: _focus,
    autofocus: true,
    onTapOutside: (_) => _focus.unfocus(),
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.done,
    autofillHints: const [AutofillHints.givenName],
    inputFormatters: [LengthLimitingTextInputFormatter(10)],
    style: HootText.headingMD,
    cursorColor: Brand.purple600,
    decoration: InputDecoration.collapsed(
      hintText: 'Type your name',
      hintStyle: HootText.headingMD.on(Brand.grey400),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Brand.purple50,
    borderRadius: BorderRadius.circular(24),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 1,
              indent: 70,
              endIndent: 18,
              color: Brand.purple200,
            ),
          child,
        ],
      ],
    ),
  );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final HootArt icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: _RowLayout(
        icon: icon,
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          padding: EdgeInsets.zero,
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          thumbColor: _onOff(Brand.white, Brand.grey500),
          trackColor: _onOff(Brand.purple500, Brand.white),
          trackOutlineColor: _onOff(Brand.purple500, Brand.grey500),
        ),
        child: _TitleAndSubtitle(title, subtitle),
      ),
    ),
  );

  static WidgetStateProperty<Color> _onOff(Color on, Color off) =>
      WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? on : off);
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.title, required this.onTap});

  final HootArt icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: _RowLayout(
        icon: icon,
        trailing: const Art.icon(HootArt.iconNext, color: Brand.purple600),
        child: Text(title, style: _titleStyle),
      ),
    ),
  );
}

class _RowLayout extends StatelessWidget {
  const _RowLayout({
    required this.icon,
    required this.trailing,
    required this.child,
    this.iconColor = Brand.white,
  });

  final HootArt icon;
  final Color iconColor;
  final Widget trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 60),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 18, 8),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: iconColor, borderRadius: BorderRadius.circular(16)),
            child: Art.icon(icon, color: Brand.purple600),
          ),
          const SizedBox(width: 14),
          Expanded(child: child),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    ),
  );
}

class _TitleAndSubtitle extends StatelessWidget {
  const _TitleAndSubtitle(this.title, this.subtitle);

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(title, style: _titleStyle),
      Text(subtitle, style: HootText.labelMD.on(Brand.grey500)),
    ],
  );
}

class _NightArt extends StatelessWidget {
  const _NightArt();

  static const _covered = 36.0;

  @override
  Widget build(BuildContext context) {
    final tabBar = MediaQuery.paddingOf(context).bottom;
    return Column(
      children: [
        Art(HootArt.settingsNight, width: MediaQuery.sizeOf(context).width),
        ColoredBox(
          color: Brand.purple100,
          child: SizedBox(width: double.infinity, height: max(tabBar - _covered, 0)),
        ),
      ],
    );
  }
}

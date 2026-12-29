import 'package:flutter/services.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _supportEmail = 'owlevbuilds@gmail.com';
const _madeBy = 'Owlev Builds';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String? _version;

  @override
  void initState() {
    super.initState();
    // ignore: discarded_futures
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _version = info.version);
  }

  Future<void> _contact() async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri(scheme: 'mailto', path: _supportEmail));
    } on PlatformException {
      // Handled below, the same as having no email app.
    }
    if (opened) return;
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: Brand.purple900,
        content: Text('Email address copied', style: HootText.labelMD.on(Brand.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: lightStatusBar,
    child: Scaffold(
      backgroundColor: Brand.purple500,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: CustomScrollView(
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(child: _Hero(version: _version)),
                  SliverFillRemaining(hasScrollBody: false, child: _sheet()),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _sheet() => Container(
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      color: Brand.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    child: Column(
      // Keeps the sunrise at the bottom on tall screens.
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text('Wake up. For real.', style: HootText.headingLG)),
              const SizedBox(height: 6),
              Text(
                'HOOT replaces the ordinary Stop button with escalating '
                'challenges that get your brain thinking and your body moving '
                '— so you actually get out of bed.',
                style: HootText.bodyLG.on(Brand.grey500),
              ),
              const SizedBox(height: 24),
              Semantics(header: true, child: Text('How it works', style: HootText.headingMD)),
              const SizedBox(height: 10),
              const _Card(
                children: [
                  _Row(
                    icon: HootArt.iconAlarm,
                    title: 'Set your alarm',
                    subtitle: 'Pick a time, days and a challenge',
                  ),
                  _Row(
                    icon: HootArt.challengeMath,
                    title: 'Finish the challenge',
                    subtitle: 'Solve math, scan, shake or walk',
                  ),
                  _Row(
                    icon: HootArt.iconHistory,
                    title: 'See how you did',
                    subtitle: 'Check how fast you got up',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Card(
                children: [
                  _Row(
                    icon: HootArt.iconMail,
                    title: 'Contact us',
                    value: _supportEmail,
                    onTap: _contact,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Made by $_madeBy',
                textAlign: TextAlign.center,
                style: HootText.labelMD.on(Brand.grey500),
              ),
            ],
          ),
        ),
        Art(HootArt.morning, width: MediaQuery.sizeOf(context).width),
      ],
    ),
  );
}

/// The back button and the title. They stay in place while the page scrolls.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: 'Back',
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tight(const Size.square(44)),
          style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          icon: const CircleAvatar(
            radius: 20,
            backgroundColor: Brand.purple600,
            child: Art.icon(HootArt.iconBack, color: Brand.white),
          ),
        ),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'About',
              textAlign: TextAlign.center,
              style: HootText.headingMD.on(Brand.white),
            ),
          ),
        ),
        // As wide as the back button, so the title is centered.
        const SizedBox(width: 44),
      ],
    ),
  );
}

/// The waving owl, the name, the tagline and the version.
class _Hero extends StatelessWidget {
  const _Hero({required this.version});

  final String? version;

  static const List<Star> _stars = [
    (x: 44, y: 42, r: 7),
    (x: 70, y: 104, r: 2.5),
    (x: 352, y: 32, r: 6),
    (x: 334, y: 124, r: 2.5),
    (x: 38, y: 168, r: 2.5),
    (x: 366, y: 182, r: 6),
    (x: 56, y: 222, r: 5),
    (x: 348, y: 236, r: 2.5),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return CustomPaint(
      painter: NightSky(
        stars: _stars,
        place: (x, y) => Offset(x * width / 402, y),
        scale: 1,
        colorOf: (_, _) => Brand.purple200,
        opacity: 1,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 13),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 88,
              backgroundColor: Brand.purple400,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(radius: 67, backgroundColor: Brand.purple300),
                  Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Art(HootArt.owlWaving, width: 160),
                  ),
                ],
              ),
            ),
            Text('HOOT', style: _nameStyle),
            Text(
              'Your buddy for better wake-ups!',
              textAlign: TextAlign.center,
              style: _titleStyle.on(Brand.white),
            ),
            const SizedBox(height: 4),
            // Keeps its space, then fades in once the version is loaded.
            AnimatedOpacity(
              opacity: version == null ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: const ShapeDecoration(color: Brand.white, shape: StadiumBorder()),
                child: Text(
                  'Version ${version ?? ''}',
                  style: HootText.labelMD.on(Brand.purple700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A light purple card with a line between its rows.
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

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.title, this.subtitle, this.value, this.onTap})
    : trailing = null;

  final HootArt icon;
  final String title;
  final String? subtitle;

  /// Shown on the right, or under the title if it doesn't fit there.
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Brand.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Art.icon(icon, color: Brand.purple600),
                ),
                const SizedBox(width: 14),
                Expanded(child: _text()),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _text() => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 10,
    runSpacing: 2,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(title, style: _titleStyle),
          if (subtitle case final subtitle?)
            Text(subtitle, style: HootText.labelMD.on(Brand.grey500)),
        ],
      ),
      if (value case final value?) Text(value, style: HootText.labelMD.on(Brand.purple700)),
    ],
  );
}

final _titleStyle = HootText.labelMD.copyWith(fontSize: 16, height: 22 / 16);
final _nameStyle = HootText.displayBrand.copyWith(
  color: Brand.white,
  fontSize: 48,
  height: 51 / 48,
  letterSpacing: 0,
);

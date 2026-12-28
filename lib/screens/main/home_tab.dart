import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/buttons.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:hoot/widgets/history_card.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:hoot/widgets/weekly_graph.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final database = context.read<AppDatabase>();

    return Stack(
      children: [
        StreamBuilder<List<HistoryData>>(
          stream: database.historyDao.watchHistory(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final List<HistoryData> history = snapshot.data ?? [];

            return ListView(
              padding: EdgeInsets.only(bottom: padding.bottom + 24),
              children: [
                _Panel(history: history),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text('Latest history', style: HootText.headingMD),
                        ),
                      ),
                      if (history.isNotEmpty)
                        QuietButton(
                          'See All',
                          onPressed: () => {},
                          style: HootText.headingMD,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        )
                      else
                        const SizedBox(height: 44),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: history.isEmpty
                      ? const EmptyState(
                          title: 'No wake-ups yet',
                          message: 'Beat your first alarm and your result will land here.',
                        )
                      : Column(
                          spacing: 12,
                          children: [
                            for (final record in history.take(5)) ...[
                              (() {
                                final duration = record.completedAt.difference(record.scheduledAt);
                                final challenge = getChallenge(record.challengeId);

                                return HistoryCard(
                                  challengeId: record.challengeId,
                                  date: shortDate(record.scheduledAt),
                                  details:
                                      '${formatTime(record.scheduledAt)} · ${challenge?.name} ${record.challengeCount} ${challenge?.suffix}',
                                  time: formatDuration(duration),
                                  status: getHistoryStatus(duration),
                                );
                              })(),
                            ],
                          ],
                        ),
                ),
              ],
            );
          },
        ),

        // Keeps the status bar readable once the panel scrolls away.
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: padding.top,
          child: const ColoredBox(color: Brand.purple500),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  final List<HistoryData> history;

  const _Panel({required this.history});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final top = MediaQuery.paddingOf(context).top;
    final hello = greeting(now);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: ColoredBox(
        color: Brand.purple500,
        child: LayoutBuilder(
          builder: (context, box) {
            final right = box.maxWidth;
            return SizedBox(
              height: top + 406,
              child: Stack(
                children: [
                  Ring(center: Offset(right - 96, top + 124), radius: 104, color: Brand.purple400),
                  Ring(center: Offset(right - 96, top + 124), radius: 76, color: Brand.purple300),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: NightSky(
                        stars: homeStars,
                        place: (x, y) => Offset(x * right / 402, top + y),
                        scale: 1,
                        colorOf: (_, _) => Brand.purple200,
                        opacity: 1,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: top + 41,
                    child: Art(
                      history.isEmpty ? HootArt.owlAsleep : HootArt.owlOneEyeOpen,
                      width: 168,
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: top + 14,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.15,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(longDate(now), style: HootText.headingMD.on(Brand.white)),
                          const SizedBox(height: 4),
                          Semantics(
                            header: true,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: right - 172),
                              child: StreamBuilder<UserSetting?>(
                                stream: context.read<AppDatabase>().userSettingsDao.watchSettings(),
                                builder: (context, snapshot) =>
                                    _Greeting(hello, snapshot.data?.name ?? ''),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 24,
                    right: 24,
                    top: top + 146,
                    child: WeeklyGraph(
                      history: [
                        for (final row in history)
                          (scheduledAt: row.scheduledAt, completedAt: row.completedAt),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 30,
                    top: top + 137,
                    child: const Art(HootArt.hands, width: 132),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting(this.hello, this.name);

  final String hello;
  final String name;

  @override
  Widget build(BuildContext context) {
    final style = HootText.headingTitle.on(Brand.white);
    if (name.isEmpty) {
      return Text('${hello.replaceFirst(' ', '\n')}!', style: style);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('$hello,', style: style),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 200),
          child: Text('$name!', maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}

import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/screens/main/tab_header.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/empty_state.dart';
import 'package:hoot/widgets/history_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  static const pageSize = 20;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> {
  // How close to the end, in pixels, the next page starts loading.
  static const _loadMoreExtent = 200.0;

  var _limit = HistoryTab.pageSize;
  late Stream<List<HistoryData>> _history = _watch();

  Stream<List<HistoryData>> _watch() =>
      context.read<AppDatabase>().historyDao.watchHistory(limit: _limit);

  bool _onScroll(ScrollNotification notification, int loaded) {
    // Fewer records than the limit means a page is still loading or none are left.
    if (loaded >= _limit && notification.metrics.extentAfter < _loadMoreExtent) {
      setState(() {
        _limit += HistoryTab.pageSize;
        _history = _watch();
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;

    return StreamBuilder<List<HistoryData>>(
      stream: _history,
      builder: (context, snapshot) {
        final List<HistoryData> history = snapshot.data ?? [];
        // The loaded records stay on screen while the next page loads.
        final loading = !snapshot.hasData && !snapshot.hasError;

        return Column(
          children: [
            TabHeader(
              'History',
              subtitle: 'How fast you got up',
              owl: history.isEmpty ? HootArt.owlAsleep : HootArt.owlOneEyeOpen,
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : _list(history, EdgeInsets.fromLTRB(24, 12, 24, bottom + 24)),
            ),
          ],
        );
      },
    );
  }

  Widget _list(List<HistoryData> history, EdgeInsets padding) {
    if (history.isEmpty) {
      return ListView(
        padding: padding,
        children: const [
          EmptyState(
            title: 'No wake-ups yet',
            message: 'Beat your first alarm and your result will land here.',
          ),
        ],
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) => _onScroll(notification, history.length),
      child: ListView.separated(
        padding: padding,
        itemCount: history.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, index) => _item(history, index),
      ),
    );
  }

  // A card, with the week's heading above the first card of each week.
  Widget _item(List<HistoryData> history, int index) {
    final card = _card(history[index]);
    final week = _weekLabel(history[index].scheduledAt);
    if (index > 0 && week == _weekLabel(history[index - 1].scheduledAt)) {
      return card;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // With the 12 px separator, this leaves 24 px above the next heading.
        if (index > 0) const SizedBox(height: 12),
        Semantics(header: true, child: Text(week, style: HootText.headingMD)),
        const SizedBox(height: 12),
        card,
      ],
    );
  }

  // Weeks start on Monday.
  String _weekLabel(DateTime date) {
    final now = DateTime.now();
    final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
    return date.isBefore(monday) ? 'Previous week' : 'This week';
  }

  Widget _card(HistoryData record) {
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
  }
}

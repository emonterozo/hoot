import 'package:hoot/core/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';
import '../theme/type.dart';
import 'art.dart';

enum HistoryStatus {
  onTime('On time', Brand.green700),
  slow('Slow', Brand.orange700),
  dismissed('Dismissed', Brand.red700);

  const HistoryStatus(this.label, this.color);
  final String label;
  final Color color;
}

class HistoryCard extends StatelessWidget {
  const HistoryCard({
    super.key,
    required this.challengeId,
    required this.date,
    required this.details,
    required this.time,
    required this.status,
  });

  final int challengeId;
  final String date;
  final String details;
  final String time;
  final HistoryStatus status;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
      decoration: BoxDecoration(color: Brand.purple50, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(16)),
            child: Art(getChallenge(challengeId)?.art ?? HootArt.iconAlarm, width: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(date, style: HootText.headingMD),
                Text(
                  details,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: HootText.labelMD.on(Brand.grey500),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 2,
            children: [
              Text(time, style: HootText.headingMD),
              Text(status.label, style: HootText.labelMD.on(status.color)),
            ],
          ),
        ],
      ),
    ),
  );
}

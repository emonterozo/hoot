import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';

class AlarmCard extends StatelessWidget {
  const AlarmCard({
    super.key,
    required this.timeOfDay,
    required this.repeatDays,
    required this.challengeId,
    required this.challenge,
    required this.isEnabled,
    required this.onChanged,
    this.name = '',
    this.onTap,
  });

  // Minutes after midnight, so 6:30 AM is 390.
  final int timeOfDay;

  // 1 is Monday and 7 is Sunday. Empty for an alarm that rings once.
  final List<int> repeatDays;

  final int challengeId;

  // The text beside the challenge icon.
  final String challenge;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;
  final String name;
  final VoidCallback? onTap;

  static final _timeStyle = HootText.headingLG.copyWith(
    fontSize: 38,
    height: 42 / 38,
    letterSpacing: -.5,
  );

  @override
  Widget build(BuildContext context) {
    final (time, period) = _time(context);
    final textColor = isEnabled ? Brand.purple900 : Brand.grey500;
    final accent = isEnabled ? Brand.purple600 : Brand.grey500;
    final id = challengeId;
    final art = getChallenge(id)?.art;

    return Material(
      color: Brand.purple50,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 9),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        TextSpan(
                          text: time,
                          style: _timeStyle.on(textColor),
                          children: [
                            if (period.isNotEmpty)
                              TextSpan(text: ' $period', style: HootText.headingMD.on(accent)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      [_days, if (name.isNotEmpty) name].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: HootText.labelMD.on(Brand.grey500),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      constraints: const BoxConstraints(minHeight: 26),
                      padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                      decoration: BoxDecoration(
                        color: Brand.white,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Art(art ?? HootArt.iconAlarm, width: 16, color: accent),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              challenge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: HootText.labelSM.on(textColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: '$time $period alarm',
                child: Switch(
                  value: isEnabled,
                  onChanged: onChanged,
                  padding: EdgeInsets.zero,
                  thumbColor: _onOff(Brand.white, Brand.grey500),
                  trackColor: _onOff(Brand.purple500, Brand.white),
                  trackOutlineColor: _onOff(Brand.purple500, Brand.grey500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static WidgetStateProperty<Color> _onOff(Color on, Color off) =>
      WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? on : off);

  /// The clock and AM or PM, which is empty when the phone uses 24-hour time.
  (String, String) _time(BuildContext context) {
    final hour = timeOfDay ~/ 60;
    final minute = '${timeOfDay % 60}'.padLeft(2, '0');
    if (MediaQuery.alwaysUse24HourFormatOf(context)) {
      return ('${'$hour'.padLeft(2, '0')}:$minute', '');
    }
    return ('${(hour + 11) % 12 + 1}:$minute', hour < 12 ? 'AM' : 'PM');
  }

  /// "Every day", "Weekdays" or "Mon, Wed, Fri".
  String get _days {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final days = {...repeatDays}.toList()..sort();
    if (days.isEmpty) return 'Once';
    if (days.length == 7) return 'Every day';
    if (days.length == 5 && days.last == 5) return 'Weekdays';
    return days.map((day) => names[day - 1]).join(', ');
  }
}

import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:hoot/core/database/app_database.dart';
import 'package:hoot/core/services/alarm_scheduler.dart';
import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/core/utils/utils.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:hoot/widgets/buttons.dart';
import 'package:hoot/widgets/delete_button.dart';
import 'package:hoot/widgets/night_sky.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> showAlarmForm(BuildContext context, {AlarmData? alarm}) {
  final dao = context.read<AppDatabase>().alarmDao;
  final scheduler = context.read<AlarmScheduler>();
  final messenger = ScaffoldMessenger.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Brand.purple950.withValues(alpha: .6),
    builder: (sheet) => AlarmForm(
      alarm: alarm,
      onSave: (entry) async {
        Navigator.pop(sheet);

        // Surprise me picks any challenge. Otherwise keep the chosen one.
        final ids = challenges.keys.toList();
        final id = entry.isRandom.value
            ? ids[Random().nextInt(ids.length)]
            : entry.challengeId.value;
        final data = entry.copyWith(challengeId: Value(id), challengeCount: Value(randomCount(id)));

        final int alarmId;
        if (alarm == null) {
          alarmId = await dao.addAlarm(data);
        } else {
          alarmId = alarm.id;
          await dao.updateAlarm(alarmId, data);
        }

        if (!await scheduler.sync(alarmId)) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text(
                'Allow notifications and alarms for HOOT in your phone '
                'settings, or this alarm may not ring.',
              ),
            ),
          );
        }
      },
      onDelete: alarm == null
          ? null
          : () async {
              Navigator.pop(sheet);
              await dao.deleteAlarm(alarm.id);
              await scheduler.sync(alarm.id);
            },
    ),
  );
}

/// The form for creating and editing an alarm.
class AlarmForm extends StatefulWidget {
  const AlarmForm({super.key, this.alarm, required this.onSave, this.onDelete});

  /// The alarm to edit, or null for a new one.
  final AlarmData? alarm;

  /// Gets only the fields in this form, so an edited alarm stays on or off.
  final ValueChanged<AlarmCompanion> onSave;

  /// The delete button only shows when this is set.
  final VoidCallback? onDelete;

  @override
  State<AlarmForm> createState() => _AlarmFormState();
}

class _AlarmFormState extends State<AlarmForm> {
  static const _challengeIds = [1, 2, 3, 4];

  late var _time = widget.alarm?.timeOfDay ?? 7 * 60;
  late final _days = {
    ...widget.alarm?.repeatDays ?? [DateTime.now().weekday],
  };
  late var _isRandom = widget.alarm?.isRandom ?? false;
  late var _challengeId = widget.alarm?.challengeId ?? _challengeIds.first;
  late final _name = TextEditingController(text: widget.alarm?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() => widget.onSave(
    AlarmCompanion.insert(
      name: Value(_name.text.trim()),
      timeOfDay: _time,
      repeatDays: _days.toList()..sort(),
      isEnabled: Value(true),
      isRandom: Value(_isRandom),
      challengeId: _isRandom ? 1 : _challengeId,
    ),
  );

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3,
    child: Material(
      color: Brand.purple500,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          const _HeaderArt(),
          const Positioned(
            left: 0,
            right: 0,
            top: 8,
            child: Center(
              child: SizedBox(
                width: 44,
                height: 5,
                child: DecoratedBox(
                  decoration: ShapeDecoration(color: Brand.purple100, shape: StadiumBorder()),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: _HeaderArt.height),
            child: _sheet(context),
          ),
          const Positioned(
            right: 97,
            top: _HeaderArt.height - 6.5,
            child: Art(HootArt.hands, width: 94),
          ),
          Positioned(
            left: 24,
            right: 190,
            top: 30,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  header: true,
                  child: Text(
                    widget.alarm == null ? 'New alarm' : 'Edit alarm',
                    style: HootText.headingTitle.on(Brand.white),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 20,
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              tooltip: 'Close',
              style: IconButton.styleFrom(
                backgroundColor: Brand.white,
                foregroundColor: Brand.purple600,
                fixedSize: const Size.square(40),
              ),
              icon: const Icon(Icons.close_rounded, size: 24),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _sheet(BuildContext context) => Material(
    color: Brand.white,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
    clipBehavior: Clip.antiAlias,
    child: Padding(
      // Keeps the name field above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 12, 24, max(24, MediaQuery.paddingOf(context).bottom + 8)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TimeWheels(time: _time, onChanged: (time) => _time = time),
            const SizedBox(height: 12),
            _repeatHeading(),
            const SizedBox(height: 10),
            Row(
              spacing: 6.5,
              children: [for (var day = 1; day <= 7; day++) Expanded(child: _day(day))],
            ),
            const SizedBox(height: 20),
            Semantics(header: true, child: Text('Challenge', style: HootText.headingMD)),
            const SizedBox(height: 10),
            _surpriseMe(),
            const SizedBox(height: 12),
            _challenges(),
            const SizedBox(height: 12),
            _nameField(),
            const SizedBox(height: 16),
            _saveButton(),
            if (widget.onDelete case final onDelete?) ...[
              const SizedBox(height: 8),
              DeleteButton('Delete alarm', onPressed: onDelete),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _repeatHeading() => Row(
    children: [
      Semantics(header: true, child: Text('Repeat', style: HootText.headingMD)),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          _repeatLabel,
          textAlign: TextAlign.end,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: HootText.labelMD.on(Brand.grey500),
        ),
      ),
    ],
  );

  String get _repeatLabel {
    final days = _days.toList()..sort();
    return switch (days) {
      [] => 'Rings once',
      [final day] => 'Every ${_dayNames[day - 1]}',
      [1, 2, 3, 4, 5] => 'Every weekday',
      [6, 7] => 'Every weekend',
      _ when days.length == 7 => 'Every day',
      _ => days.map((day) => _dayNames[day - 1].substring(0, 3)).join(', '),
    };
  }

  Widget _day(int day) => _Option(
    label: _dayNames[day - 1],
    selected: _days.contains(day),
    radius: 16,
    onTap: () => setState(() {
      if (!_days.remove(day)) _days.add(day);
    }),
    child: Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(_dayNames[day - 1].substring(0, 3), style: HootText.labelMD),
        ),
      ),
    ),
  );

  Widget _surpriseMe() => MergeSemantics(
    child: Material(
      color: Brand.purple50,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _isRandom = !_isRandom),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
          child: Row(
            children: [
              const _IconTile(Icon(Icons.shuffle_rounded, color: Brand.purple600)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Surprise me', style: _fieldLabel),
                    Text('HOOT picks the challenge', style: HootText.labelMD.on(Brand.grey500)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(
                value: _isRandom,
                onChanged: (on) => setState(() => _isRandom = on),
                padding: EdgeInsets.zero,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                thumbColor: _onOff(Brand.white, Brand.grey500),
                trackColor: _onOff(Brand.purple500, Brand.white),
                trackOutlineColor: _onOff(Brand.purple500, Brand.grey500),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// Fades instead of hiding, so the sheet doesn't jump.
  Widget _challenges() => ExcludeSemantics(
    excluding: _isRandom,
    child: IgnorePointer(
      ignoring: _isRandom,
      child: AnimatedOpacity(
        opacity: _isRandom ? .4 : 1,
        duration: const Duration(milliseconds: 150),
        child: IntrinsicHeight(
          child: Row(
            spacing: 10,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final id in _challengeIds) Expanded(child: _challenge(id))],
          ),
        ),
      ),
    ),
  );

  Widget _challenge(int id) {
    final challenge = getChallenge(id);
    final name = challenge?.name ?? '';
    return _Option(
      label: name,
      selected: !_isRandom && id == _challengeId,
      radius: 24,
      onTap: () => setState(() => _challengeId = id),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 12, 4, 14),
        child: Column(
          children: [
            _IconTile(Art(challenge?.art ?? HootArt.iconAlarm, width: 24)),
            const SizedBox(height: 8),
            Text(
              // The last word goes on its own line, as in the design.
              name.replaceFirst(RegExp(r' (?=\S+$)'), '\n'),
              textAlign: TextAlign.center,
              style: HootText.labelSM,
            ),
          ],
        ),
      ),
    );
  }

  Widget _nameField() {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: color, width: 2),
    );
    return TextField(
      controller: _name,
      textAlign: TextAlign.end,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      cursorColor: Brand.purple500,
      style: HootText.bodyLG,
      maxLength: 15,
      decoration: InputDecoration(
        filled: true,
        fillColor: Brand.purple50,
        hintText: 'Optional',
        hintStyle: HootText.bodyLG.on(Brand.grey500),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 18, right: 12),
          child: Text('Alarm Name', style: _fieldLabel),
        ),
        prefixIconConstraints: const BoxConstraints(),
        contentPadding: const EdgeInsets.fromLTRB(0, 15, 18, 15),
        enabledBorder: border(Brand.purple300),
        focusedBorder: border(Brand.purple500),
      ),
    );
  }

  Widget _saveButton() => PillButton(
    onPressed: _save,
    height: 56,
    color: Brand.purple500,
    pressedColor: Brand.purple600,
    child: Text('Save alarm', style: HootText.actionLG.on(Brand.white)),
  );
}

const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

final _fieldLabel = HootText.labelMD.copyWith(fontSize: 16, height: 22 / 16);

WidgetStateProperty<Color> _onOff(Color on, Color off) =>
    WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? on : off);

/// The night sky and the owl, drawn at the design's size from the right edge.
class _HeaderArt extends StatelessWidget {
  const _HeaderArt();

  static const height = 88.0;

  @override
  Widget build(BuildContext context) => Positioned(
    right: 0,
    top: 0,
    width: 402,
    height: height + 32,
    child: Stack(
      children: [
        const Ring(center: Offset(258, 74), radius: 70, color: Brand.purple400),
        const Ring(center: Offset(258, 74), radius: 52, color: Brand.purple300),
        Positioned.fill(
          child: CustomPaint(
            painter: NightSky(
              stars: const [(x: 160, y: 22, r: 5), (x: 182, y: 72, r: 2.5)],
              place: Offset.new,
              scale: 1,
              colorOf: (_, _) => Brand.purple200,
              opacity: 1,
            ),
          ),
        ),
        const Positioned(left: 198, top: 13, child: Art(HootArt.owlThinking, width: 120)),
      ],
    ),
  );
}

/// The white square behind an icon.
class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);

  final Widget icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Brand.white, borderRadius: BorderRadius.circular(16)),
    child: icon,
  );
}

/// A day or a challenge that can be picked.
class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.selected,
    required this.radius,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final double radius;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    selected: selected,
    button: true,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: selected ? Brand.purple100 : Brand.purple50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: selected ? const BorderSide(color: Brand.purple500, width: 3) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    ),
  );
}

/// Hour, minute and AM or PM. AM and PM are left out when the phone uses
/// 24-hour time.
class _TimeWheels extends StatefulWidget {
  const _TimeWheels({required this.time, required this.onChanged});

  /// Minutes after midnight.
  final int time;
  final ValueChanged<int> onChanged;

  @override
  State<_TimeWheels> createState() => _TimeWheelsState();
}

class _TimeWheelsState extends State<_TimeWheels> {
  late var _hour = widget.time ~/ 60;
  late var _minute = widget.time % 60;

  void _set({int? hour, int? minute}) {
    setState(() {
      _hour = hour ?? _hour;
      _minute = minute ?? _minute;
    });
    widget.onChanged(_hour * 60 + _minute);
  }

  static String _twoDigits(int n) => '$n'.padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final digits = HootText.headingLG.copyWith(fontSize: 38, height: 42 / 38, letterSpacing: -.5);
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        height: 132,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 52,
              decoration: BoxDecoration(
                color: Brand.purple50,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Wheel(
                  label: 'Hour',
                  // 12 comes first, because 12 AM is hour 0.
                  values: use24Hour
                      ? [for (var h = 0; h < 24; h++) _twoDigits(h)]
                      : [for (var h = 0; h < 12; h++) '${h == 0 ? 12 : h}'],
                  selected: use24Hour ? _hour : _hour % 12,
                  style: digits,
                  onChanged: (i) => _set(hour: use24Hour ? i : _hour ~/ 12 * 12 + i),
                ),
                SizedBox(
                  width: 0,
                  child: OverflowBox(
                    maxWidth: 20,
                    child: ExcludeSemantics(child: Text(':', style: digits)),
                  ),
                ),
                _Wheel(
                  label: 'Minute',
                  values: [for (var m = 0; m < 60; m++) _twoDigits(m)],
                  selected: _minute,
                  style: digits,
                  onChanged: (i) => _set(minute: i),
                ),
                if (!use24Hour)
                  _Wheel(
                    label: 'AM or PM',
                    values: const ['AM', 'PM'],
                    selected: _hour ~/ 12,
                    loops: false,
                    style: HootText.headingLG.on(Brand.purple600),
                    onChanged: (i) => _set(hour: i * 12 + _hour % 12),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({
    required this.label,
    required this.values,
    required this.selected,
    required this.style,
    required this.onChanged,
    this.loops = true,
  });

  final String label;
  final List<String> values;
  final int selected;
  final TextStyle style;
  final ValueChanged<int> onChanged;
  final bool loops;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(initialItem: widget.selected);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(int by) => _controller.animateToItem(
    _controller.selectedItem + by,
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final values = widget.values;
    final selected = widget.selected;
    final canStepUp = widget.loops || selected < values.length - 1;
    final canStepDown = widget.loops || selected > 0;
    final items = [
      for (final (i, value) in values.indexed)
        Center(
          child: Text(
            value,
            style: i == selected
                ? widget.style
                : HootText.headingLG.copyWith(fontSize: 24, height: 28 / 24).on(Brand.purple400),
          ),
        ),
    ];
    return Semantics(
      label: widget.label,
      value: values[selected],
      increasedValue: canStepUp ? values[(selected + 1) % values.length] : null,
      decreasedValue: canStepDown ? values[(selected - 1) % values.length] : null,
      onIncrease: canStepUp ? () => _step(1) : null,
      onDecrease: canStepDown ? () => _step(-1) : null,
      excludeSemantics: true,
      child: SizedBox(
        width: 88,
        child: ListWheelScrollView.useDelegate(
          controller: _controller,
          physics: const FixedExtentScrollPhysics(),
          itemExtent: 48,
          diameterRatio: 4,
          onSelectedItemChanged: widget.onChanged,
          childDelegate: widget.loops
              ? ListWheelChildLoopingListDelegate(children: items)
              : ListWheelChildListDelegate(children: items),
        ),
      ),
    );
  }
}

import 'dart:math';

import 'package:hoot/core/utils/constants.dart';
import 'package:hoot/screens/challenge/challenge_layout.dart';
import 'package:hoot/theme/brand.dart';
import 'package:hoot/theme/type.dart';
import 'package:hoot/widgets/art.dart';
import 'package:material_ui/material_ui.dart';

/// A problem with one right answer among three.
class MathProblem {
  const MathProblem(this.text, this.answer, this.choices);

  /// Gets harder with every [level].
  factory MathProblem.make(int level, Random random) {
    int between(int min, int max) => min + random.nextInt(max - min + 1);
    final String text;
    final int answer;
    if (level == 0) {
      final (a, b) = (between(11, 29), between(3, 9));
      (text, answer) = ('$a + $b', a + b);
    } else if (level == 1) {
      final (a, b) = (between(13, 48), between(13, 48));
      (text, answer) = ('$a + $b', a + b);
    } else {
      final (a, b, c) = (between(3, 9), between(3, 9), between(2, 9));
      (text, answer) = ('$a × $b + $c', a * b + c);
    }
    final off = [-10, -2, -1, 1, 2, 10].where((n) => answer + n > 0).toList()..shuffle(random);
    final choices = [answer, answer + off[0], answer + off[1]]..sort();
    return MathProblem(text, answer, choices);
  }

  final String text;
  final int answer;
  final List<int> choices;
}

/// Solve [count] problems. A wrong tap brings a new problem, so tapping through
/// the choices doesn't work.
class MathChallenge extends StatefulWidget {
  const MathChallenge({super.key, required this.count, required this.onDone, this.intro});

  final int count;
  final VoidCallback onDone;

  /// Replaces "Tap the right answer." until the first tap.
  final String? intro;

  @override
  State<MathChallenge> createState() => _MathChallengeState();
}

class _MathChallengeState extends State<MathChallenge> {
  final _random = Random();
  late var _problem = MathProblem.make(0, _random);
  late var _hint = widget.intro ?? _tapHint;
  var _solved = 0;
  int? _picked;

  static const _tapHint = 'Tap the right answer.';

  bool get _isRight => _picked == _problem.answer;

  Future<void> _pick(int choice) async {
    if (_picked != null) return;
    setState(() {
      _picked = choice;
      if (_isRight) _solved++;
      _hint = !_isRight
          ? 'Not quite. Here comes a new one!'
          : _solved < widget.count
          ? 'Correct! Next one coming up.'
          : 'Correct! You did it!';
    });
    await Future<void>.delayed(Duration(milliseconds: _isRight ? 900 : 1500));
    if (!mounted) return;
    if (_solved == widget.count) return widget.onDone();
    setState(() {
      _problem = MathProblem.make(_solved, _random);
      _picked = null;
      _hint = _tapHint;
    });
  }

  @override
  Widget build(BuildContext context) {
    // The number of the problem on screen, also while its result shows.
    final number = _picked != null && _isRight ? _solved : _solved + 1;
    return ChallengeLayout(
      title: challenges[1]!.name,
      art: _owl,
      sheet: ChallengeSheet(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            // Leaves some air below the hint on tall phones.
            MediaQuery.paddingOf(context).bottom +
                (MediaQuery.sizeOf(context).height > 760 ? 54 : 20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Problem $number of ${widget.count}', style: HootText.headingMD),
              const SizedBox(height: 10),
              ChallengeBars(count: widget.count, done: _solved),
              const SizedBox(height: 20),
              Container(
                height: 116,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Brand.purple50,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${_problem.text} = ?',
                    style: HootText.headingLG.copyWith(
                      fontSize: 60,
                      height: 68 / 60,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                spacing: 12,
                children: [
                  for (final choice in _problem.choices)
                    Expanded(
                      child: _Choice(
                        choice,
                        onTap: _picked == null ? () => _pick(choice) : null,
                        isRight: choice == _picked ? _isRight : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Semantics(
                liveRegion: true,
                child: Text(
                  _hint,
                  textAlign: TextAlign.center,
                  style: challengeLabel.on(
                    _picked == null
                        ? Brand.grey500
                        : _isRight
                        ? Brand.green700
                        : Brand.red700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The owl holds on to the sheet, and reacts to each answer.
  Widget _owl(Size space) {
    final scale = min(1.0, space.height / 236);
    // Too small to be seen on very short screens.
    if (scale < .4) return const SizedBox();
    final width = 230 * scale;
    final x = space.width / 2;
    final (art, showing) = switch (_picked) {
      null => (HootArt.owlThinking, 144),
      _ when _isRight => (HootArt.owlCheering, 184),
      _ => (HootArt.owlStop, 144),
    };
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Everything but the claws stays behind the sheet.
        Positioned.fill(
          child: ClipRect(
            child: Stack(
              children: [
                for (final (radius, color) in [(134.0, Brand.purple500), (100.0, Brand.purple400)])
                  Ring(
                    center: Offset(x, space.height - 86 * scale),
                    radius: radius * scale,
                    color: color,
                  ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutBack,
                  left: x - width / 2,
                  top: space.height - showing * scale,
                  child: Art(art, width: width),
                ),
              ],
            ),
          ),
        ),
        if (_picked == null)
          Positioned(
            left: x - 90.4 * scale,
            top: space.height - 12.3 * scale,
            child: Art(HootArt.hands, width: 180.7 * scale),
          ),
      ],
    );
  }
}

/// An answer to tap. It sinks when pressed, and stays down once picked.
class _Choice extends StatefulWidget {
  const _Choice(this.value, {required this.onTap, required this.isRight});

  final int value;

  /// Null while a result shows.
  final VoidCallback? onTap;

  /// Null if this isn't the picked answer.
  final bool? isRight;

  @override
  State<_Choice> createState() => _ChoiceState();
}

class _ChoiceState extends State<_Choice> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isRight = widget.isRight;
    final (face, edge) = switch (isRight) {
      null => (Brand.purple50, Brand.purple200),
      true => (Brand.green600, Brand.green800),
      false => (Brand.red700, Brand.red800),
    };
    final radius = BorderRadius.circular(24);
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: Opacity(
          opacity: widget.onTap == null && isRight == null ? .45 : 1,
          child: SizedBox(
            height: 104,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  top: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: edge, borderRadius: radius),
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 80),
                  left: 0,
                  right: 0,
                  top: _pressed || isRight != null ? 6 : 0,
                  height: 96,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(color: face, borderRadius: radius),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${widget.value}',
                            style: HootText.headingLG.copyWith(
                              fontSize: 52,
                              height: 60 / 52,
                              letterSpacing: -1,
                              color: isRight == null ? Brand.purple900 : Brand.white,
                            ),
                          ),
                        ),
                      ),
                      if (isRight != null)
                        Positioned(
                          right: -6,
                          top: -10,
                          child: Container(
                            width: 37,
                            height: 37,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: face,
                              shape: BoxShape.circle,
                              border: Border.all(color: Brand.white, width: 3),
                            ),
                            child: Art(
                              isRight ? HootArt.iconCheck : HootArt.iconClose,
                              width: 22,
                              color: Brand.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

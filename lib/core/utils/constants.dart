import 'package:hoot/widgets/art.dart';

const Map<int, ({String name, HootArt art, int min, int max, int step})> challenges = {
  1: (name: 'Solve math', art: HootArt.challengeMath, min: 3, max: 5, step: 1),
  2: (name: 'Scan QR code', art: HootArt.challengeScan, min: 2, max: 4, step: 1),
  3: (name: 'Shake phone', art: HootArt.challengeShakePhone, min: 10, max: 30, step: 5),
  4: (name: 'Take steps', art: HootArt.challengeWalkSteps, min: 20, max: 40, step: 5),
  5: (name: 'No challenge', art: HootArt.challengeNone, min: 0, max: 0, step: 0),
};

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const fullDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

import 'package:hoot/widgets/art.dart';

const Map<int, ({String name, HootArt art, String suffix})> challenges = {
  1: (name: 'Solve math', art: HootArt.challengeMath, suffix: 'problems'),
  2: (name: 'Scan QR code', art: HootArt.challengeScan, suffix: 'scans'),
  3: (name: 'Shake phone', art: HootArt.challengeShakePhone, suffix: 'times'),
  4: (name: 'Walk', art: HootArt.challengeWalkSteps, suffix: 'steps'),
};

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const fullDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

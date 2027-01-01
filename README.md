# HOOT

**An alarm app that keeps ringing until you finish a challenge, such as solving math, scanning QR codes or taking steps.**

Status: Completed · Category: Mobile app

![Three HOOT screens: a ringing alarm, the welcome screen and a math challenge](docs/images/cover.webp)

## Why HOOT

Most alarms can be dismissed with one tap, which makes it easy to go back to sleep. They also do little to help you build a consistent morning routine.

HOOT replaces the usual Stop button with quick challenges that get your brain and body moving. It also records how long you took to get up, so you can see your progress.

## Features

- **Four wake-up challenges:** Solve math, scan QR codes, shake your phone or take steps.
- **Surprise me:** Let HOOT pick the challenge for an alarm.
- **Repeating alarms:** Ring once, or on the days you choose.
- **Limited snooze:** Snooze for 5 minutes, up to 3 times.
- **Wake-up history:** See how quickly you beat each alarm, with a weekly graph and average.
- **Your choice of sound:** Use the HOOT sound or your phone's own alarm.
- **Saved on your phone:** No account needed. Alarms and history stay on the device.

### Challenges

| Challenge    | How to beat it                                           |
| ------------ | -------------------------------------------------------- |
| Solve math   | Answer 3 to 5 problems. A wrong answer brings a new one. |
| Scan QR code | Scan 2 to 4 different codes. Product barcodes count too. |
| Shake phone  | Shake your phone 10 to 30 times.                         |
| Take steps   | Walk 20 to 40 steps with your phone in hand.             |

## Screenshots

![Three HOOT screens: a ringing alarm asking for a challenge, a math problem, and an introduction to the moving challenges](docs/images/challenges.webp)

![HOOT challenge that asks you to scan QR codes](docs/images/scan-qr.webp)

## Tech stack

| Technology                                                    | Used for                           |
| ------------------------------------------------------------- | ---------------------------------- |
| [Flutter](https://flutter.dev/) and [Dart](https://dart.dev/) | The app                            |
| [Drift](https://pub.dev/packages/drift)                       | Local database                     |
| [Provider](https://pub.dev/packages/provider)                 | Sharing the database and scheduler |
| [Alarm](https://pub.dev/packages/alarm)                       | Scheduling and ringing alarms      |
| [Mobile Scanner](https://pub.dev/packages/mobile_scanner)     | QR code and barcode scanning       |
| [Sensors Plus](https://pub.dev/packages/sensors_plus)         | Detecting shakes and steps         |

## Getting started

### Requirements

- Flutter 3.47 or newer, with Dart 3.14.4 or newer
- Android Studio for Android, or Xcode on a Mac for iOS 15 or newer
- A real phone for the QR code, shake and step challenges

### Installation

```bash
git clone https://github.com/emonterozo/hoot.git
cd hoot
flutter pub get
```

### Run it

Connect a phone or start an emulator, then run:

```bash
flutter run
```

## Usage

1. **Set an alarm.** Pick a time, the days it repeats and a challenge.
2. **Allow notifications and alarms** when HOOT asks. Without them, the alarm may not ring.
3. **Beat the challenge.** When the alarm rings, tap **Stop** and finish the challenge to turn it off.
4. **See how you did.** Check your time in the history.

You can turn challenges off in the settings. The alarm then stops right away.

### Phone access

| HOOT uses                | Why                                                               |
| ------------------------ | ----------------------------------------------------------------- |
| Notifications and alarms | To ring on time and show the alarm on your screen.                |
| Camera                   | To scan codes. If it isn't available, you can solve math instead. |
| Motion sensor            | To count shakes and steps.                                        |

## Project structure

```text
lib/
├── core/
│   ├── daos/         Database queries
│   ├── database/     Drift database
│   ├── services/     Alarm scheduling
│   ├── tables/       Alarm, history and settings tables
│   └── utils/        Constants and helpers
├── screens/
│   ├── intro/        Welcome and onboarding
│   ├── main/         Home, alarms, history and settings
│   ├── ring/         Ringing alarm
│   └── challenge/    Wake-up challenges
├── theme/            Colors and text styles
└── widgets/          Shared components
assets/               Illustrations, sound and fonts
test/                 Widget tests
```

## Development

| Command              | What it does                                         |
| -------------------- | ---------------------------------------------------- |
| `make format`        | Checks the formatting.                               |
| `make analyze`       | Runs the Flutter analyzer.                           |
| `make test`          | Runs the tests.                                      |
| `make quality_check` | Runs all three checks.                               |
| `make generate`      | Regenerates the Drift code after you change a table. |

## License

This repository has no open source license yet, so all rights are reserved. The Figtree and Gabarito fonts are under the SIL Open Font License, included in [`assets/fonts`](assets/fonts).

---

Built by [Eric Monterozo](https://github.com/emonterozo) under **Owlev Builds**. Building Ideas Into Software.

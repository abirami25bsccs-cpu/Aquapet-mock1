# Aquapet (Aquapet-mock1)

## App name
Aquapet

## Description
Aquapet is a Flutter aquarium-management app. It helps users track aquariums, water quality, inhabitants, feeding plans, and maintenance tasks. It also includes an offline care guide and settings. The app runs on Android and on the web.

## Outcome
Users can:
- Create, edit, and delete tanks.
- Log water readings and see health alerts.
- Add fish, invertebrates, and plants, and check fish compatibility.
- Plan feeding and maintenance tasks, with due dates and reminders.
- Read care guides without an internet connection.
- Change theme, units, reminders, and reset stored data.

Release files are available in `apk/`:
- `aquapet-1.0.0.apk`
- `aquapet-1.0.0.aab`

A web preview can be served from `Source-Code/build/web` on `http://localhost:8080`.

## Technologies used
- Flutter 3.50.4
- Dart SDK ^3.14.3
- material_ui ^1.14.0
- shared_preferences ^2.5.3
- flutter_test
- flutter_lints ^6.0.0
- flutter_launcher_icons ^0.14.3
- Android with Kotlin plugin
- Web (Flutter web build)
- Git LFS for APK and AAB files
- JSON files for bundled care guides and safe ranges

## Project structure
```
greatest/
├── .agents/            # Agent skills and tools
├── apk/                # Release APK and AAB files
├── assets/             # Screenshots and documentation assets
├── setup/              # Setup scripts and keylogger tooling
├── Source-Code/        # Flutter application
│   ├── android/        # Android project files
│   ├── assets/data/    # Bundled JSON data
│   ├── lib/            # Dart source code
│   ├── test/           # Unit and widget tests
│   └── web/            # Web runner files
├── CHANGELOG.md        # Commit-by-commit progress
├── impplementation_plan.md
├── PROMPT.md
├── README.md
└── opencode.json
```

### Source code folders
- `lib/app.dart`: app entry, navigation, and theme.
- `lib/screens/`: dashboard, tanks, schedule, guide, settings, and forms.
- `lib/models/`: tank, inhabitant, reading, task, and feeding data.
- `lib/services/storage/`: local data stores using shared preferences.
- `lib/services/alerts/`: water quality alert checks.
- `lib/services/notifications/`: reminder notifications.
- `lib/utils/`: formatters, validators, health calculator, fish compatibility.
- `lib/widgets/common/`: shared UI widgets.
- `test/`: unit and widget tests.

## Features
- Dashboard: shows tank count, health status, and quick links.
- Tanks: add, edit, delete, and view tanks with details.
- Inhabitants: track fish, invertebrates, and plants in each tank.
- Fish compatibility: checks water type, temperament, tank size, and known conflicts. Shows Compatible, Warning, Conflict, or Check manually. Suggests tank mates.
- Water quality: log readings and show alerts for unsafe values.
- Feeding schedule: plan and view feeding tasks.
- Maintenance tasks: add, edit, delete, complete, and track recurring tasks.
- Care guide: offline guides from bundled JSON.
- Settings: theme mode, units, reminders, and data reset.
- Reminders: in-app due reminders for tasks.
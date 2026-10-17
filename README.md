# FitPulse

FitPulse is a premium dark fitness journal with a high-energy lime accent and manual activity tracking.

## Features

- Daily step, session, duration, and calorie summary calculated from stored activity
- Workout category cards with practical session guidance
- Create, edit, delete, and review custom workout records
- Manual steps, distance-adjacent movement duration, and estimated calories
- Seven-day activity chart, workout history, profile settings, goals, and achievements
- Hive persistence and explicit demo-data loading

## Important tracking note

FitPulse does **not** collect sensor, location, or wearable data. Steps and activities are clearly labelled as manually entered.

## Stack and run

Flutter, Provider, Hive, `fl_chart`, Intl, and SharedPreferences.

```bash
flutter pub get
flutter run
```

## Folder architecture

`lib/` includes dedicated architecture folders for screens, widgets, models, services, providers, and utilities. This compact portfolio release keeps the feature implementation together in `main.dart` for rapid review.

## Screenshots

Capture the Pulse dashboard, Train catalogue, Progress history, and Profile screens after launching.

## Future improvements

Optional Health Connect/HealthKit integrations (with consent), custom routines, and exportable monthly reports.

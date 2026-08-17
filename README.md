# Lustre

Original glass-style Android home screen widgets. Built with Flutter and native Kotlin.

The app is free, works offline, and does not use Firebase, a backend, accounts, or paid APIs.

## What’s inside

- 25 home screen widgets: clock, battery, calendar, photo, quotes, compass, music, shortcuts
- Live previews and per-widget glass customization
- 26 on-device wallpapers (preview, save, set)
- Local favorites, search, light/dark theme
- Native `AppWidgetProvider` tiles, `TextClock` time, device sensors, battery, calendar, and media keys

## Run

```bash
flutter pub get
flutter run
```

Android 8.0+ (API 26). After install, add tiles from the app with **Add widget**, or long-press the home screen and choose Lustre.

Calendar permission is requested only for the upcoming-events widget. Photos stay on the device. Compass uses the magnetometer and accelerometer. Music controls use Android media keys.

## Project layout

- `lib/` — Flutter gallery, customization, wallpapers, settings
- `android/app/src/main/kotlin/com/lustre/lustre/widget/` — home screen widgets and system integrations

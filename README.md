## Description

A scheduling app where you can block off times of your day using reusable day types. Build a day type once (e.g. workday, restday), assign it to each day of the week, and see your whole day laid out on an auto-fitting 24-hour timeline.

## About

Write your own description of the app here.

Website: https://ddxmusic68.github.io/ddxwebsite/

## Features

- Home screen with a full-day 24-hour timeline that auto-fits everything on screen (no scrolling) and places time blocks at their time of day.
- Zoom controls: pinch, Ctrl/Cmd + scroll wheel, and on-screen buttons zoom in on short blocks; Fit restores the full day.
- Alternating block colors, a summary header showing the current time block, and block details on tap.
- Weekly screen to assign a day type (e.g. workday, restday) to each day of the week.
- Edit screen to create day types and add non-overlapping time blocks to them, with multiline descriptions.
- Block-start reminders: notifications at the start of each scheduled block (Settings → Reminders). Weekly on Android, next-occurrence toasts on Windows.
- Local JSON persistence (survives restarts). Dropbox sync is planned but not implemented.
- Export/import your schedule as a JSON backup (Settings → Export Data / Import), with a clear copyable error dialog if a file isn't a valid backup.
- Clear Local Data to wipe the schedule and settings from disk.
- Light, dark, and system theme options.

## Architecture

```
lib/
├── app.dart                  # MainApp (theme + providers) and AppShell (bottom nav)
├── main.dart                 # Entrypoint
├── models/
│   ├── day_of_week.dart      # Weekday enum
│   ├── day_type_model.dart   # DayType (name, description, time blocks)
│   └── time_block_model.dart # TimeBlock (name, description, start/end minutes)
├── providers/
│   ├── schedule_provider.dart# Day types + week mapping state, export/import, persistence
│   └── settings_provider.dart# Theme preference + reminders toggle
├── screens/
│   ├── edit_screen.dart      # Create/edit day types and time blocks
│   ├── home_screen.dart      # Day timeline view
│   ├── settings_screen.dart  # Theme, reminders, export/import, clear data
│   ├── weekly_screen.dart    # Assign day types to weekdays
│   └── wip_screen.dart       # Placeholder for unbuilt features
├── services/
│   ├── database_service.dart # File-backed ScheduleStore
│   ├── reminder_service.dart # ReminderScheduler + local notifications impl
│   ├── schedule_codec.dart   # JSON encode/decode + backup validation
│   ├── schedule_store.dart   # ScheduleStore interface + ScheduleData
│   └── settings_store.dart   # SettingsStore interface + file impl
├── utils/
│   ├── app_storage.dart      # App data directory resolution
│   ├── constants.dart
│   ├── ids.dart
│   ├── reminder_plan.dart    # Pure reminder planning (next occurrence, ids)
│   └── time_format.dart
└── widgets/
    ├── day_timeline.dart     # Full-day auto-fit timeline with zoom
    ├── error_dialog.dart     # Copyable error dialog
    ├── reminders_sync.dart   # Keeps scheduled reminders in sync
    ├── time_block_editor.dart# Time block form (name, description, times)
    └── week_menu.dart        # 7-day selector
```

## Dependencies

| Package | Purpose |
|---|---|
| provider | State management (settings + schedule) |
| path_provider | Locate the app data directory for JSON storage |
| package_info_plus | Version info on the settings screen |
| flutter_local_notifications | Scheduled reminders (Android + Windows) |
| timezone | Timezone-aware scheduling for reminders |
| flutter_timezone | Device timezone for reminders |
| file_selector | Native save/open dialogs for export/import |

## Development

```bash
flutter pub get       # Install dependencies
flutter run            # Run the app
flutter analyze        # Lint check (uses flutter_lints)
flutter test           # Run the test suite
```

Tests live in the `test/` directory and run with `flutter test`.

## Platform Support

| Platform | Status |
|---|---|
| Android | Supported |
| Windows | Supported |
| Linux | Supported |
| iOS | Unknown |
| macOS | Unknown |
| Web | Unsupported |

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Run `flutter analyze` and `flutter test` before committing.
4. Open a pull request with a description of your changes.

## Todo
- [ ] make errors red and come up from the bottom of the screen
- [ ] make it so you create a time block and you can use that for multiple days
- [ ] 

## Changelog
### Version 1.2.0

### Version 1.1.1
- [X] make current time auto update

### Version 1.1.0
- [X] make about section
- [X] make time blocks editable from home menu
- [X] make colors alternate on home menu instead of order they were created
- [X] a stats menu where you can see the hours per thing per week
- [X] make it so you can add sleep routine and it will crop that off
- [X] get rid of top task and highlight which task is currently selected
- [X] make it so you can edit multiple at a time

### Version 1.0.0
- [X] shrink top and bottom nav bars
- [X] alternate colors
- [X] remove colors
- [X] make blocks expandable
- [X] add zoom to timeline
- [X] make week menu vertical
- [X] make all times use PM and AM
- [X] add multiline description
- [X] finish readme
- [X] make icon
- [X] change name to ddxSchedule in apps
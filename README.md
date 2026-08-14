## Description

A scheduling app where you can block off times of your day using reusable day types.

## Features

- Home screen with a full-day 24-hour timeline (no scrolling) that places time blocks at their time of day.
- Weekly screen to assign a day type (e.g. workday, restday) to each day of the week.
- Edit screen to create day types and add non-overlapping time blocks to them.
- Local JSON persistence (survives restarts). Dropbox sync is planned but not implemented.
- Android block-start reminders: weekly notifications at the start of each scheduled time block (Settings → Reminders).

## Dropbox Sync Setup

Dropbox sync requires your own Dropbox app credentials. No API keys are baked into the app.

1. Go to [Dropbox App Console](https://www.dropbox.com/developers/apps).
2. Click **Create app** and choose **Scoped access** → **Full Dropbox** (or App folder).
3. Under the **Permissions** tab, enable `files.content.write` and `files.content.read`, then click **Submit**.
4. Copy the **App key** from the app's overview page.
5. In ddxJournal, open **Settings** → **Dropbox Sync** → **Connect**.
6. Enter your App key, then authorize the app in your browser and paste the authorization code back into the app.

Once connected, use **Sync Now** in settings to sync manually. Auto-sync runs on app startup when enabled.

## Architecture

```
lib/
├── app.dart                  # MainApp (theme + providers) and AppShell (bottom nav)
├── main.dart                 # Entrypoint
├── models/
│   ├── day_of_week.dart      # Weekday enum
│   ├── day_type_model.dart   # DayType (name, color, time blocks)
│   └── time_block_model.dart # TimeBlock (start/end minutes, color)
├── providers/
│   ├── schedule_provider.dart# Day types + week mapping state, JSON persistence
│   └── settings_provider.dart# Theme preference + reminders toggle
├── screens/
│   ├── edit_screen.dart      # Create/edit day types and time blocks
│   ├── home_screen.dart      # Day timeline view
│   ├── settings_screen.dart
│   ├── weekly_screen.dart    # Assign day types to weekdays
│   └── wip_screen.dart
├── services/
│   ├── database_service.dart # File-backed ScheduleStore (schedule.json)
│   ├── reminder_service.dart # ReminderScheduler + local notifications impl
│   ├── schedule_store.dart   # ScheduleStore interface + ScheduleData
│   └── settings_store.dart   # SettingsStore interface + file impl
├── utils/
│   ├── constants.dart
│   ├── ids.dart
│   ├── reminder_plan.dart    # Pure reminder planning (next occurrence, ids)
│   └── time_format.dart
└── widgets/
    ├── day_timeline.dart     # Full-day auto-fit timeline
    ├── reminders_sync.dart   # Keeps scheduled reminders in sync
    └── week_menu.dart        # 7-day selector
```

## Dependencies

| Package | Purpose |
|---|---|
| provider | State management (settings + schedule) |
| path_provider | Locate documents directory for JSON storage |
| package_info_plus | Version info on the settings screen |
| flutter_local_notifications | Android scheduled reminders |
| timezone | Timezone-aware scheduling for reminders |
| flutter_timezone | Device timezone for reminders |

## Development

```bash
flutter pub get       # Install dependencies
flutter run            # Run the app
flutter analyze        # Lint check (uses flutter_lints)
```

Tests live in the `test/` directory and run with `flutter test`.

## Platform Support

| Platform | Status |
|---|---|
| Android | Supported |
| iOS | Unknown |
| Web | Unsupported |
| Linux | Unknown |
| macOS | Unknown |
| Windows | Supported |

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Run `flutter analyze` before committing.
4. Open a pull request with a description of your changes.

## Todo
- [X] make week menu vertical
- [X] make all times use PM and AM
- [ ] add multiline description
- [ ] finish readme
- [ ] make icon
- [X] remove colors
- [X] make blocks expandable
- [X] add zoom to timeline
- [ ] make zoom work with scroll wheel
- [X] shrink top and bottom nav bars
- [X] alternate colors
- [ ] make errors red and come up from the bottom of the screen

## Changelog
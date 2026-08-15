import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../widgets/error_dialog.dart';
import 'about_screen.dart';
import 'wip_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          return ListView(
            children: [
              const _SectionHeader(title: 'Appearance'),
              RadioGroup<AppThemeMode>(
                groupValue: settings.themeMode,
                onChanged: (mode) {
                  if (mode != null) settings.setThemeMode(mode);
                },
                child: Column(
                  children: [
                    _ThemeTile(
                      title: 'System',
                      value: AppThemeMode.system,
                    ),
                    _ThemeTile(
                      title: 'Light',
                      value: AppThemeMode.light,
                    ),
                    _ThemeTile(
                      title: 'Dark',
                      value: AppThemeMode.dark,
                    ),
                  ],
                ),
              ),
              const Divider(),
              const _SectionHeader(title: 'Reminders'),
              SwitchListTile(
                secondary: const Icon(Icons.notifications_active_outlined),
                title: const Text('Block start reminders'),
                subtitle: const Text('Notify at the start of each time block'),
                value: settings.remindersEnabled,
                onChanged: settings.setRemindersEnabled,
              ),
              const Divider(),
              const _SectionHeader(title: 'Sync'),
              _WipTile(
                icon: Icons.cloud,
                title: 'Connect to Dropbox',
                subtitle: 'Sync data across devices',
                feature: 'Dropbox sync',
              ),
              _WipTile(
                icon: Icons.sync,
                title: 'Sync Now',
                subtitle: 'Push pending changes',
                feature: 'Sync',
              ),
              const Divider(),
              const _SectionHeader(title: 'Data'),
              _ExportTile(),
              _ImportTile(),
              _ClearLocalDataTile(),
              _WipTile(
                icon: Icons.cloud_off,
                title: 'Clear Cloud Data',
                subtitle: 'Delete all synced data',
                feature: 'Clear cloud data',
              ),
              const Divider(),
              const _SectionHeader(title: 'Info'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('Learn more about this app'),
                trailing: const Icon(Icons.chevron_right, size: 18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  );
                },
              ),
              const Divider(),
              const _VersionTile(),
            ],
          );
        },
      ),
    );
  }
}

class _ExportTile extends StatelessWidget {
  const _ExportTile();

  Future<void> _export(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final location = await getSaveLocation(
        suggestedName: 'ddx_schedule_backup.json',
        acceptedTypeGroups: const [
          XTypeGroup(label: 'JSON', extensions: ['json']),
        ],
      );
      if (location == null || !context.mounted) return;
      final json = context.read<ScheduleProvider>().exportJson();
      await File(location.path).writeAsString(json);
      messenger.showSnackBar(
        SnackBar(content: Text('Exported to ${location.path}')),
      );
    } catch (e) {
      if (!context.mounted) return;
      await showCopyableErrorDialog(
        context,
        title: 'Export failed',
        error: e,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.upload_file),
      title: const Text('Export Data'),
      subtitle: const Text('Save data to file'),
      onTap: () => _export(context),
    );
  }
}

class _ImportTile extends StatelessWidget {
  const _ImportTile();

  Future<void> _import(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await openFile(
        acceptedTypeGroups: const [
          XTypeGroup(label: 'JSON', extensions: ['json']),
        ],
      );
      if (file == null || !context.mounted) return;
      final content = await file.readAsString();
      if (!context.mounted) return;

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Replace current schedule?'),
          content: const Text(
            'Importing will replace all current day types and week '
            'assignments with the contents of the file.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Replace'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      await context.read<ScheduleProvider>().importJson(content);
      messenger.showSnackBar(const SnackBar(content: Text('Schedule imported')));
    } catch (e) {
      if (!context.mounted) return;
      await showCopyableErrorDialog(
        context,
        title: 'Import failed',
        error: e,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.download),
      title: const Text('Import Data'),
      subtitle: const Text('Load data from file'),
      onTap: () => _import(context),
    );
  }
}

class _ClearLocalDataTile extends StatelessWidget {
  const _ClearLocalDataTile();

  Future<void> _clear(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear local data?'),
        content: const Text(
          'This will permanently delete all day types, week assignments, '
          'and settings on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await context.read<ScheduleProvider>().clearAll();
      if (!context.mounted) return;
      await context.read<SettingsProvider>().reset();
      messenger.showSnackBar(
        const SnackBar(content: Text('Local data cleared')),
      );
    } catch (e) {
      if (!context.mounted) return;
      await showCopyableErrorDialog(
        context,
        title: 'Clear failed',
        error: e,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.delete_outline),
      title: const Text('Clear Local Data'),
      subtitle: const Text('Delete all data on this device'),
      onTap: () => _clear(context),
    );
  }
}

class _WipTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String feature;

  const _WipTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.feature,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.mintDark),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.mintLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'WIP',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WipScreen(feature: feature)),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String title;
  final AppThemeMode value;

  const _ThemeTile({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Radio<AppThemeMode>(
          value: value,
        ),
        Text(title),
      ],
    );
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile();

  static final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        final String label;
        if (snapshot.connectionState != ConnectionState.done) {
          label = '...';
        } else if (snapshot.hasError) {
          debugPrint('PackageInfo error: ${snapshot.error}');
          label = 'Unknown';
        } else {
          final version = snapshot.data?.version ?? '';
          final buildNumber = snapshot.data?.buildNumber ?? '';
          label = version.isEmpty && buildNumber.isEmpty
              ? 'Unknown'
              : 'v$version+$buildNumber';
        }
        return ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('Version'),
          subtitle: Text(label),
        );
      },
    );
  }
}

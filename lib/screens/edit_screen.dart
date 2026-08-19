import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/day_type_model.dart';
import '../models/time_block_model.dart';
import '../providers/schedule_provider.dart';
import '../utils/ids.dart';
import '../utils/time_format.dart';
import '../widgets/time_block_editor.dart';
import '../widgets/time_picker_field.dart';
import 'settings_screen.dart';

class EditScreen extends StatelessWidget {
  const EditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit'),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Settings',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Day Types'),
              Tab(text: 'Time Blocks'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _DayTypesTab(),
            _TimeBlocksTab(),
          ],
        ),
      ),
    );
  }
}

class _DayTypesTab extends StatelessWidget {
  const _DayTypesTab();

  Future<void> _openForm(BuildContext context, {DayType? initial}) async {
    final schedule = context.read<ScheduleProvider>();
    final dayType = await showDialog<DayType>(
      context: context,
      builder: (_) => _DayTypeFormDialog(initial: initial),
    );
    if (dayType == null) return;
    if (initial == null) {
      await schedule.addDayType(dayType);
    } else {
      await schedule.updateDayType(dayType);
    }
  }

  Future<void> _confirmDelete(BuildContext context, DayType dayType) async {
    final schedule = context.read<ScheduleProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete day type?'),
        content: Text(
          'This will also remove all time blocks in "${dayType.name}".',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await schedule.deleteDayType(dayType.id);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Day Type'),
            ),
          ),
        ),
        if (schedule.dayTypes.isEmpty)
          const Expanded(
            child: Center(child: Text('No day types yet.')),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: schedule.dayTypes.length,
              itemBuilder: (context, index) {
                final dayType = schedule.dayTypes[index];
                return ListTile(
                  leading: Icon(Icons.event_note_outlined),
                  title: Text(dayType.name),
                  subtitle: Text(
                    dayType.description.isEmpty
                        ? '${dayType.timeBlocks.length} time blocks'
                        : dayType.description,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit',
                        onPressed: () => _openForm(context, initial: dayType),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: () => _confirmDelete(context, dayType),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TimeBlocksTab extends StatefulWidget {
  const _TimeBlocksTab();

  @override
  State<_TimeBlocksTab> createState() => _TimeBlocksTabState();
}

class _TimeBlocksTabState extends State<_TimeBlocksTab> {
  String? _selectedId;

  DayType? _resolveSelection(List<DayType> dayTypes) {
    if (dayTypes.isEmpty) return null;
    for (final dayType in dayTypes) {
      if (dayType.id == _selectedId) return dayType;
    }
    return dayTypes.first;
  }

  Future<void> _openBlockForm(
    BuildContext context,
    DayType dayType, {
    TimeBlock? initial,
  }) async {
    final schedule = context.read<ScheduleProvider>();
    final block = await showDialog<TimeBlock>(
      context: context,
      builder: (_) => _TimeBlockFormDialog(
        initial: initial,
        existing: dayType.timeBlocks,
        sleepStartMinutes: dayType.sleepStartMinutes,
        sleepEndMinutes: dayType.sleepEndMinutes,
      ),
    );
    if (block == null) return;
    if (initial == null) {
      await schedule.addTimeBlock(dayType.id, block);
    } else {
      await schedule.updateTimeBlock(dayType.id, block);
    }
  }

  Future<void> _confirmDeleteBlock(
    BuildContext context,
    DayType dayType,
    TimeBlock block,
  ) async {
    final schedule = context.read<ScheduleProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete time block?'),
        content: Text('Remove "${block.name}" from ${dayType.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await schedule.deleteTimeBlock(dayType.id, block.id);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final dayTypes = schedule.dayTypes;
    final resolved = _resolveSelection(dayTypes);

    if (resolved == null) {
      return const Center(
        child: Text('Create a day type first in the Day Types tab.'),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Day type',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButton<String>(
                    value: resolved.id,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final dayType in dayTypes)
                        DropdownMenuItem(
                          value: dayType.id,
                          child: Text(
                            dayType.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _selectedId = value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () => _openBlockForm(context, resolved),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        if (resolved.timeBlocks.isEmpty)
          const Expanded(
            child: Center(child: Text('No time blocks yet.')),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: resolved.timeBlocks.length,
              itemBuilder: (context, index) {
                final block = resolved.timeBlocks[index];
                final subtitle = block.description.isEmpty
                    ? '${formatTime(block.startMinutes)} - '
                        '${formatTime(block.endMinutes)}'
                    : '${formatTime(block.startMinutes)} - '
                        '${formatTime(block.endMinutes)} - '
                        '${block.description}';
                return ListTile(
                  leading: Icon(Icons.schedule_outlined),
                  title: Text(block.name),
                  subtitle: Text(
                    subtitle,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit',
                        onPressed: () =>
                            _openBlockForm(context, resolved, initial: block),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Delete',
                        onPressed: () =>
                            _confirmDeleteBlock(context, resolved, block),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _DayTypeFormDialog extends StatefulWidget {
  const _DayTypeFormDialog({this.initial});

  final DayType? initial;

  @override
  State<_DayTypeFormDialog> createState() => _DayTypeFormDialogState();
}

class _DayTypeFormDialogState extends State<_DayTypeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late bool _hasSleep;
  late int _sleepStartMinutes;
  late int _sleepEndMinutes;
  String? _sleepError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.initial?.description ?? '');
    _hasSleep = widget.initial?.hasSleepSchedule ?? false;
    _sleepStartMinutes = widget.initial?.sleepStartMinutes ?? 1380; // 11 PM
    _sleepEndMinutes = widget.initial?.sleepEndMinutes ?? 420; // 7 AM
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickSleepTime({required bool isStart}) async {
    final current = isStart ? _sleepStartMinutes : _sleepEndMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _sleepStartMinutes = picked.hour * 60 + picked.minute;
      } else {
        _sleepEndMinutes = picked.hour * 60 + picked.minute;
      }
      _sleepError = null;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_hasSleep && _sleepStartMinutes == _sleepEndMinutes) {
      setState(() => _sleepError = 'Sleep start and end must differ.');
      return;
    }
    final blocks = widget.initial?.timeBlocks ?? const [];
    if (_hasSleep) {
      final tempDayType = DayType(
        id: '',
        name: '',
        sleepStartMinutes: _sleepStartMinutes,
        sleepEndMinutes: _sleepEndMinutes,
      );
      for (final block in blocks) {
        if (tempDayType.blockOverlapsSleep(block)) {
          setState(() {
            _sleepError =
                'Time block "${block.name}" overlaps with sleep hours '
                '(${formatTime(_sleepEndMinutes)} – ${formatTime(_sleepStartMinutes)}). '
                'Adjust the block first.';
          });
          return;
        }
      }
    }
    Navigator.pop(
      context,
      DayType(
        id: widget.initial?.id ?? newId('daytype'),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        timeBlocks: blocks,
        sleepStartMinutes: _hasSleep ? _sleepStartMinutes : null,
        sleepEndMinutes: _hasSleep ? _sleepEndMinutes : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(widget.initial == null ? 'New Day Type' : 'Edit Day Type'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) =>
                  (value == null || value.trim().isEmpty) ? 'Enter a name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              minLines: 3,
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Sleep schedule'),
              subtitle: const Text('Crop sleeping hours from the timeline'),
              value: _hasSleep,
              onChanged: (value) => setState(() {
                _hasSleep = value;
                _sleepError = null;
              }),
            ),
            if (_hasSleep) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TimePickerField(
                      label: 'Sleep begins',
                      minutes: _sleepStartMinutes,
                      onTap: () => _pickSleepTime(isStart: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TimePickerField(
                      label: 'Sleep ends',
                      minutes: _sleepEndMinutes,
                      onTap: () => _pickSleepTime(isStart: false),
                    ),
                  ),
                ],
              ),
            ],
            if (_sleepError != null) ...[
              const SizedBox(height: 12),
              Text(
                _sleepError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}

class _TimeBlockFormDialog extends StatelessWidget {
  const _TimeBlockFormDialog({
    this.initial,
    required this.existing,
    this.sleepStartMinutes,
    this.sleepEndMinutes,
  });

  final TimeBlock? initial;
  final List<TimeBlock> existing;
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(initial == null ? 'New Time Block' : 'Edit Time Block'),
      content: TimeBlockEditor(
        initial: initial,
        existing: existing,
        onSaved: (block) => Navigator.pop(context, block),
        onCancel: () => Navigator.pop(context),
        sleepStartMinutes: sleepStartMinutes,
        sleepEndMinutes: sleepEndMinutes,
      ),
    );
  }
}

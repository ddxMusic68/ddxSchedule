import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/day_type_model.dart';
import '../models/time_block_model.dart';
import '../providers/schedule_provider.dart';
import '../utils/constants.dart';
import '../utils/ids.dart';
import '../utils/time_format.dart';

class EditScreen extends StatelessWidget {
  const EditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit'),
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
                  leading: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: dayType.color,
                      shape: BoxShape.circle,
                    ),
                  ),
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
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: dayType.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  dayType.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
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
                    ? '${formatMinutes(block.startMinutes)} - '
                        '${formatMinutes(block.endMinutes)}'
                    : '${formatMinutes(block.startMinutes)} - '
                        '${formatMinutes(block.endMinutes)} - '
                        '${block.description}';
                return ListTile(
                  leading: Container(
                    width: 6,
                    height: 40,
                    decoration: BoxDecoration(
                      color: block.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  title: Text(block.name),
                  subtitle: Text(
                    subtitle,
                    maxLines: 1,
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
  late Color _color;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.initial?.description ?? '');
    _color = widget.initial?.color ?? AppColors.palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      DayType(
        id: widget.initial?.id ?? newId('daytype'),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        color: _color,
        timeBlocks: widget.initial?.timeBlocks ?? const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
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
            ),
            const SizedBox(height: 16),
            _ColorPicker(
              selected: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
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

class _TimeBlockFormDialog extends StatefulWidget {
  const _TimeBlockFormDialog({this.initial, required this.existing});

  final TimeBlock? initial;
  final List<TimeBlock> existing;

  @override
  State<_TimeBlockFormDialog> createState() => _TimeBlockFormDialogState();
}

class _TimeBlockFormDialogState extends State<_TimeBlockFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late int _startMinutes;
  late int _endMinutes;
  late Color _color;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.initial?.description ?? '');
    _startMinutes = widget.initial?.startMinutes ?? 9 * 60;
    _endMinutes = widget.initial?.endMinutes ?? 17 * 60;
    _color = widget.initial?.color ?? AppColors.palette[1];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final current = isStart ? _startMinutes : _endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startMinutes = picked.hour * 60 + picked.minute;
      } else {
        _endMinutes = picked.hour * 60 + picked.minute;
      }
      _invalid = false;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_endMinutes <= _startMinutes) {
      setState(() => _invalid = true);
      return;
    }
    final block = TimeBlock(
      id: widget.initial?.id ?? newId('block'),
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      startMinutes: _startMinutes,
      endMinutes: _endMinutes,
      color: _color,
    );
    final overlaps = widget.existing
        .any((b) => b.id != block.id && b.overlapsWith(block));
    if (overlaps) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.pop(context, block);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(widget.initial == null ? 'New Time Block' : 'Edit Time Block'),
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
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _TimePickerField(
                    label: 'Start',
                    minutes: _startMinutes,
                    onTap: () => _pickTime(isStart: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimePickerField(
                    label: 'End',
                    minutes: _endMinutes,
                    onTap: () => _pickTime(isStart: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ColorPicker(
              selected: _color,
              onChanged: (color) => setState(() => _color = color),
            ),
            if (_invalid) ...[
              const SizedBox(height: 12),
              Text(
                'End time must be after start time and the block must not '
                'overlap other blocks in this day type.',
                style: TextStyle(color: scheme.error, fontSize: 12),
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

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.minutes,
    required this.onTap,
  });

  final String label;
  final int minutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(formatMinutes(minutes)),
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onChanged});

  final Color selected;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final color in AppColors.palette)
          GestureDetector(
            onTap: () => onChanged(color),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: color == selected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

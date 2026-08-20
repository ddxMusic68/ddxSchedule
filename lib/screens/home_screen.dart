import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/day_of_week.dart';
import '../models/time_block_model.dart';
import '../providers/schedule_provider.dart';
import '../utils/time_format.dart';
import '../widgets/day_timeline.dart';
import '../widgets/time_block_editor.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.clock = DateTime.now});

  final DateTime Function() clock;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  late DateTime _selectedDate;
  String? _selectedBlockId;
  bool _selectionMode = false;
  int _selectionStepMinutes = 15;
  final Set<String> _selectedBlockIds = {};

  @override
  void initState() {
    super.initState();
    final now = widget.clock();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeDay(int days) {
    setState(() {
      _selectedBlockId = null;
      _exitSelectionMode();
      _selectedDate =
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day + days);
    });
  }

  void _goToToday() {
    setState(() {
      _selectedBlockId = null;
      _exitSelectionMode();
      final now = widget.clock();
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  void _exitSelectionMode() {
    _selectionMode = false;
    _selectedBlockIds.clear();
  }

  void _onBlockLongPress(TimeBlock block) {
    setState(() {
      _selectionMode = true;
      _selectedBlockIds.add(block.id);
      _selectedBlockId = null;
    });
  }

  void _onBlockTapInSelection(TimeBlock block) {
    setState(() {
      if (_selectedBlockIds.contains(block.id)) {
        _selectedBlockIds.remove(block.id);
        if (_selectedBlockIds.isEmpty) {
          _selectionMode = false;
        }
      } else {
        _selectedBlockIds.add(block.id);
      }
    });
  }

  bool _canShiftBlocks(List<TimeBlock> allBlocks, Set<String> ids, int delta,
      {int? sleepStartMinutes, int? sleepEndMinutes}) {
    for (final block in allBlocks) {
      if (!ids.contains(block.id)) continue;
      final newStart = block.startMinutes + delta;
      final newEnd = block.endMinutes + delta;
      if (newStart < 0 || newEnd > 1440) return false;
      if (sleepStartMinutes != null && sleepEndMinutes != null) {
        final awakeStart = sleepEndMinutes;
        final awakeEnd = sleepStartMinutes;
        if (newStart < awakeStart || newEnd > awakeEnd) return false;
      }
      final shifted = block.copyWith(startMinutes: newStart, endMinutes: newEnd);
      for (final other in allBlocks) {
        if (other.id == block.id || ids.contains(other.id)) continue;
        if (shifted.overlapsWith(other)) return false;
      }
    }
    return true;
  }

  Future<void> _shiftSelected(int delta) async {
    final schedule = context.read<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    if (dayType == null) return;

    final allBlocks = dayType.timeBlocks;
    if (!_canShiftBlocks(
      allBlocks,
      _selectedBlockIds,
      delta,
      sleepStartMinutes: dayType.sleepStartMinutes,
      sleepEndMinutes: dayType.sleepEndMinutes,
    )) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot move: would overlap another block or go out of bounds')),
      );
      return;
    }

    final updatedBlocks = [
      for (final block in allBlocks)
        if (_selectedBlockIds.contains(block.id))
          block.copyWith(
            startMinutes: block.startMinutes + delta,
            endMinutes: block.endMinutes + delta,
          )
        else
          block,
    ];
    await schedule.bulkUpdateTimeBlocks(dayType.id, updatedBlocks);
  }

  Future<void> _showBlockDetails(TimeBlock block) async {
    if (_selectionMode) {
      _onBlockTapInSelection(block);
      return;
    }
    final schedule = context.read<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    if (dayType == null) return;
    setState(() => _selectedBlockId = block.id);
    final edited = await showDialog<TimeBlock>(
      context: context,
      builder: (_) => _BlockInfoDialog(
        block: block,
        onEdit: () async {
          Navigator.pop(context);
          final result = await showDialog<TimeBlock>(
            context: context,
            builder: (_) => TimeBlockEditDialog(
              initial: block,
              existing: dayType.timeBlocks,
              sleepStartMinutes: dayType.sleepStartMinutes,
              sleepEndMinutes: dayType.sleepEndMinutes,
            ),
          );
          if (result != null && mounted) {
            await context.read<ScheduleProvider>().updateTimeBlock(
              dayType.id,
              result,
            );
          }
        },
      ),
    );
    if (edited != null && mounted) {
      await context.read<ScheduleProvider>().updateTimeBlock(
        dayType.id,
        edited,
      );
    }
    if (mounted) setState(() => _selectedBlockId = null);
  }

  Future<void> _onDoubleTapAtMinutes(int minutes) async {
    final schedule = context.read<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    if (dayType == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No day type assigned for this day')),
        );
      }
      return;
    }

    final snapped = (minutes / 15).round() * 15;
    final start = snapped.clamp(0, 1439);
    final end = (start + 60).clamp(0, 1440);

    final result = await showDialog<TimeBlock>(
      context: context,
      builder: (_) => TimeBlockEditDialog(
        title: 'Create Time Block',
        initial: TimeBlock(
          id: '',
          name: '',
          startMinutes: start,
          endMinutes: end,
        ),
        existing: dayType.timeBlocks,
        sleepStartMinutes: dayType.sleepStartMinutes,
        sleepEndMinutes: dayType.sleepEndMinutes,
      ),
    );
    if (result != null && mounted) {
      await schedule.addTimeBlock(dayType.id, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    final blocks = dayType?.timeBlocks ?? const <TimeBlock>[];
    final now = widget.clock();
    final isToday = _selectedDate == DateTime(now.year, now.month, now.day);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 44,
        title: const Text('Home'),
        titleTextStyle: Theme.of(context).textTheme.titleMedium,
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
      ),
      body: Column(
        children: [
          _DateBar(
            label:
                '${weekday.label}, ${_months[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}',
            showTodayButton: !isToday,
            onPrevious: () => _changeDay(-1),
            onNext: () => _changeDay(1),
            onToday: _goToToday,
          ),
          if (dayType == null)
            const _EmptyBanner(
              text: 'No day type assigned for this day. Assign one in the Week tab.',
            )
          else if (dayType.timeBlocks.isEmpty)
            _EmptyBanner(
              text: '${dayType.name} has no time blocks yet. Add them in the Edit tab.',
            ),
          Expanded(
            child: DayTimeline(
              blocks: blocks,
              now: isToday ? now : null,
              selectedBlockId: _selectionMode ? null : _selectedBlockId,
              selectedBlockIds: _selectionMode ? _selectedBlockIds : null,
              onBlockTap: _showBlockDetails,
              onBlockLongPress: _onBlockLongPress,
              onDoubleTapAtMinutes: _onDoubleTapAtMinutes,
              sleepStartMinutes: dayType?.sleepStartMinutes,
              sleepEndMinutes: dayType?.sleepEndMinutes,
            ),
          ),
          if (_selectionMode && _selectedBlockIds.isNotEmpty)
            _SelectionToolbar(
              count: _selectedBlockIds.length,
              stepMinutes: _selectionStepMinutes,
              onStepChanged: (m) => setState(() => _selectionStepMinutes = m),
              onShift: _shiftSelected,
              onDone: () => setState(_exitSelectionMode),
            ),
        ],
      ),
    );
  }
}

class _DateBar extends StatelessWidget {
  const _DateBar({
    required this.label,
    required this.showTodayButton,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final String label;
  final bool showTodayButton;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: 'Previous day',
            onPressed: onPrevious,
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          TextButton(
            onPressed: showTodayButton ? onToday : null,
            child: const Text('Today'),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: 'Next day',
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _BlockInfoDialog extends StatelessWidget {
  const _BlockInfoDialog({required this.block, this.onEdit});

  final TimeBlock block;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(block.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timer_outlined, size: 16, color: scheme.onSurfaceVariant),
              const SizedBox(width: 8),
              Text(formatDuration(block.durationMinutes)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            block.description.isEmpty ? 'No description' : block.description,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        if (onEdit != null)
          TextButton(
            onPressed: onEdit,
            child: const Text('Edit'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _EmptyBanner extends StatelessWidget {
  const _EmptyBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectionToolbar extends StatelessWidget {
  const _SelectionToolbar({
    required this.count,
    required this.stepMinutes,
    required this.onStepChanged,
    required this.onShift,
    required this.onDone,
  });

  final int count;
  final int stepMinutes;
  final ValueChanged<int> onStepChanged;
  final ValueChanged<int> onShift;
  final VoidCallback onDone;

  String _label(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0 && m > 0) return '${h}h ${m}m';
    if (h > 0) return '${h}h';
    return '${m}m';
  }

  Future<void> _pickStep(BuildContext context) async {
    final controller = TextEditingController(text: '$stepMinutes');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Step size'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            suffixText: 'minutes',
          ),
          onSubmitted: (v) {
            final n = int.tryParse(v);
            if (n != null && n > 0 && n <= 720) Navigator.pop(ctx, n);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(controller.text);
              if (n != null && n > 0 && n <= 720) Navigator.pop(ctx, n);
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
    if (result != null) onStepChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Icon(Icons.check_circle, size: 18, color: scheme.primary),
            const SizedBox(width: 6),
            Text(
              '$count selected',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.remove, size: 20),
              tooltip: '-${_label(stepMinutes)}',
              visualDensity: VisualDensity.compact,
              onPressed: () => onShift(-stepMinutes),
            ),
            GestureDetector(
              onTap: () => _pickStep(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _label(stepMinutes),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add, size: 20),
              tooltip: '+${_label(stepMinutes)}',
              visualDensity: VisualDensity.compact,
              onPressed: () => onShift(stepMinutes),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.check, size: 20),
              tooltip: 'Done',
              onPressed: onDone,
            ),
          ],
        ),
      ),
    );
  }
}

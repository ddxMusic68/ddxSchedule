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

  @override
  void initState() {
    super.initState();
    final now = widget.clock();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _changeDay(int days) {
    setState(() {
      _selectedBlockId = null;
      _selectedDate =
          DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day + days);
    });
  }

  void _goToToday() {
    setState(() {
      _selectedBlockId = null;
      final now = widget.clock();
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  Future<void> _showBlockDetails(TimeBlock block) async {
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

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    final blocks = dayType?.timeBlocks ?? const <TimeBlock>[];
    final now = widget.clock();
    final isToday = _selectedDate == DateTime(now.year, now.month, now.day);
    final nowMinutes = now.hour * 60 + now.minute;
    TimeBlock? currentBlock;
    if (isToday) {
      for (final block in blocks) {
        if (nowMinutes >= block.startMinutes && nowMinutes < block.endMinutes) {
          currentBlock = block;
          break;
        }
      }
    }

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
          if (dayType != null)
            _SummaryHeader(
              title: currentBlock == null
                  ? dayType.name
                  : 'current: ${currentBlock.name}, '
                      '${formatTime(currentBlock.startMinutes)}-'
                      '${formatTime(currentBlock.endMinutes)}',
              description: currentBlock?.description ?? dayType.description,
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
              selectedBlockId: _selectedBlockId,
              onBlockTap: _showBlockDetails,
              sleepStartMinutes: dayType?.sleepStartMinutes,
              sleepEndMinutes: dayType?.sleepEndMinutes,
            ),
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

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onPrimaryContainer;
    return Container(
      key: const ValueKey('current-block-header'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
            ),
          ),
          if (description.isNotEmpty)
            Expanded(
              child: Text(
                description,
                textAlign: TextAlign.right,
                style: TextStyle(color: foreground.withValues(alpha: 0.8)),
              ),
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

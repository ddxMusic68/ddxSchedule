import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/day_of_week.dart';
import '../models/day_type_model.dart';
import '../models/time_block_model.dart';
import '../providers/schedule_provider.dart';
import '../utils/time_format.dart';
import '../widgets/day_timeline.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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
    final now = DateTime.now();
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
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  Future<void> _showBlockDetails(TimeBlock block) async {
    setState(() => _selectedBlockId = block.id);
    await showDialog<void>(
      context: context,
      builder: (_) => _BlockInfoDialog(block: block),
    );
    if (mounted) setState(() => _selectedBlockId = null);
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate == DateTime(now.year, now.month, now.day);
  }

  @override
  Widget build(BuildContext context) {
    final schedule = context.watch<ScheduleProvider>();
    final weekday = Weekday.fromDateTime(_selectedDate);
    final dayType = schedule.dayTypeForWeekday(weekday);
    final blocks = dayType?.timeBlocks ?? const <TimeBlock>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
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
            showTodayButton: !_isToday,
            onPrevious: () => _changeDay(-1),
            onNext: () => _changeDay(1),
            onToday: _goToToday,
          ),
          if (dayType != null) _DayTypeHeader(dayType: dayType),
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
              now: _isToday ? DateTime.now() : null,
              selectedBlockId: _selectedBlockId,
              onBlockTap: _showBlockDetails,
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

class _DayTypeHeader extends StatelessWidget {
  const _DayTypeHeader({required this.dayType});

  final DayType dayType;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = scheme.onPrimaryContainer;
    return Container(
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
              dayType.name,
              style: TextStyle(color: foreground, fontWeight: FontWeight.bold),
            ),
          ),
          if (dayType.description.isNotEmpty)
            Expanded(
              child: Text(
                dayType.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
  const _BlockInfoDialog({required this.block});

  final TimeBlock block;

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

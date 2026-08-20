import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class _Slice {
  const _Slice(this.label, this.minutes);
  final String label;
  final int minutes;
}

class WeeklyPieChart extends StatelessWidget {
  const WeeklyPieChart({super.key, required this.minutesByLabel});

  /// Map of label (block name) → total minutes across the week.
  final Map<String, int> minutesByLabel;

  static const _palette = [
    Color(0xFF5CB8A5), // mint
    Color(0xFFF4845F), // coral
    Color(0xFF6C9BD2), // blue
    Color(0xFFF2C94C), // gold
    Color(0xFFBB6BD9), // purple
    Color(0xFF76C893), // green
    Color(0xFFE07A5F), // terracotta
    Color(0xFF3D85C6), // steel blue
    Color(0xFFE6AA68), // amber
    Color(0xFF9B5DE5), // violet
  ];

  @override
  Widget build(BuildContext context) {
    if (minutesByLabel.isEmpty) {
      return const SizedBox.shrink();
    }

    final slices = [
      for (final entry in minutesByLabel.entries)
        _Slice(entry.key, entry.value),
    ]..sort((a, b) => b.minutes.compareTo(a.minutes));

    final totalMinutes = slices.fold<int>(0, (sum, s) => sum + s.minutes);
    final totalHours = totalMinutes / 60;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Weekly Breakdown',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${totalHours.toStringAsFixed(1)} hours tracked',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: [
                for (final (i, slice) in slices.indexed)
                  PieChartSectionData(
                    value: slice.minutes.toDouble(),
                    color: _palette[i % _palette.length],
                    radius: 50,
                    title: '',
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final (i, slice) in slices.indexed)
              _LegendItem(
                color: _palette[i % _palette.length],
                label: slice.label,
                minutes: slice.minutes,
                totalMinutes: totalMinutes,
              ),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.minutes,
    required this.totalMinutes,
  });

  final Color color;
  final String label;
  final int minutes;
  final int totalMinutes;

  @override
  Widget build(BuildContext context) {
    final pct = totalMinutes > 0 ? (minutes / totalMinutes * 100) : 0.0;
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    final timeStr = mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label  $timeStr (${pct.toStringAsFixed(0)}%)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

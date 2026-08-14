import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import '../models/time_block_model.dart';
import '../utils/constants.dart';
import '../utils/time_format.dart';

class DayTimeline extends StatefulWidget {
  const DayTimeline({
    super.key,
    required this.blocks,
    this.hourHeight = 40,
    this.fitToHeight = true,
    this.now,
  });

  final List<TimeBlock> blocks;

  /// Fixed pixel height of one hour slot; only used when [fitToHeight] is
  /// false.
  final double hourHeight;

  /// When true the timeline fills the available height with the whole 24h
  /// visible at once (no scrolling). When false a fixed [hourHeight] is used
  /// and the timeline scrolls.
  final bool fitToHeight;

  final DateTime? now;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  final ScrollController _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNow());
  }

  @override
  void didUpdateWidget(DayTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.now != oldWidget.now) {
      _jumpToNow();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _jumpToNow() {
    if (widget.fitToHeight) return;
    final now = widget.now;
    if (now == null || !_controller.hasClients) return;
    final target = (now.hour - 2).clamp(0, 22) * widget.hourHeight;
    _controller.jumpTo(target.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    if (widget.fitToHeight) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final hourHeight =
              (constraints.maxHeight - 2 * _TimelineBody._verticalPadding) / 24;
          return _TimelineBody(
            blocks: widget.blocks,
            hourHeight: hourHeight,
            now: widget.now,
            labelMode: _LabelMode.everyTwoHours,
          );
        },
      );
    }

    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        child: SizedBox(
          height: 24 * widget.hourHeight,
          child: _TimelineBody(
            blocks: widget.blocks,
            hourHeight: widget.hourHeight,
            now: widget.now,
            labelMode: _LabelMode.everyHour,
          ),
        ),
      ),
    );
  }
}

enum _LabelMode { everyHour, everyTwoHours }

class _TimelineBody extends StatelessWidget {
  static const double _labelWidth = 38;
  static const double _labelHeight = 14;
  static const double _verticalPadding = 16;

  const _TimelineBody({
    required this.blocks,
    required this.hourHeight,
    required this.now,
    required this.labelMode,
  });

  final List<TimeBlock> blocks;
  final double hourHeight;
  final DateTime? now;
  final _LabelMode labelMode;

  double _nowY(DateTime now) {
    final minutes = now.hour * 60 + now.minute;
    return minutes / 60 * hourHeight;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var hour = 0; hour <= 24; hour++)
            Positioned(
              left: 0,
              right: 0,
              top: hour * hourHeight,
              child: Container(
                height: 1,
                color: hour % 2 == 0
                    ? scheme.outlineVariant
                    : scheme.surfaceContainerHighest,
              ),
            ),
        for (var hour = 0; hour <= 24; hour++)
          if (labelMode == _LabelMode.everyHour || hour % 2 == 0)
            Positioned(
                left: 0,
                top: hour * hourHeight - _labelHeight / 2,
                width: _labelWidth,
                child: Text(
                  labelMode == _LabelMode.everyHour
                      ? formatMinutes(hour * 60)
                      : formatAmPm(hour * 60),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          if (now != null)
            Positioned(
              left: _labelWidth,
              right: 0,
              top: _nowY(now!),
              child: Row(
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.coral,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Expanded(
                    child: SizedBox(
                      height: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.coral),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          for (final block in blocks)
            Positioned(
              left: _labelWidth + 8,
              right: 8,
              top: block.startMinutes / 60 * hourHeight + 2,
              height: math.max(block.durationMinutes / 60 * hourHeight - 4, 4),
              child: _TimeBlockBar(block: block),
            ),
        ],
      ),
    );
  }
}

class _TimeBlockBar extends StatelessWidget {
  const _TimeBlockBar({required this.block});

  final TimeBlock block;

  @override
  Widget build(BuildContext context) {
    final foreground = onColor(block.color);
    return Container(
      width: double.infinity,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: block.color,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: foreground.withValues(alpha: 0.35)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showTime = constraints.maxHeight >= 34;
          final showName = constraints.maxHeight >= 20;
          if (!showName) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  block.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                if (showTime)
                  Text(
                    '${formatMinutes(block.startMinutes)}-'
                    '${formatMinutes(block.endMinutes)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground.withValues(alpha: 0.8),
                      fontSize: 9,
                      height: 1.2,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

@Preview(name: 'DayTimeline', size: Size(320, 480))
Widget dayTimelinePreview() => const DayTimeline(
  fitToHeight: false,
  now: null,
  blocks: [
    TimeBlock(
      id: 'preview_1',
      name: 'Work',
      startMinutes: 540,
      endMinutes: 1020,
      color: Color(0xFF00CC66),
    ),
    TimeBlock(
      id: 'preview_2',
      name: 'Gym',
      startMinutes: 1080,
      endMinutes: 1200,
      color: Color(0xFF4C6FFF),
    ),
  ],
);

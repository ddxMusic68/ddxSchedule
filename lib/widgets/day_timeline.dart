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
    this.hourHeight = 60,
    this.now,
  });

  final List<TimeBlock> blocks;
  final double hourHeight;
  final DateTime? now;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  static const double _labelWidth = 44;
  static const double _labelHeight = 18;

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
    final now = widget.now;
    if (now == null || !_controller.hasClients) return;
    final target = (now.hour - 2).clamp(0, 22) * widget.hourHeight;
    _controller.jumpTo(target.toDouble());
  }

  double _nowY(DateTime now) {
    final minutes = now.hour * 60 + now.minute;
    return minutes / 60 * widget.hourHeight;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalHeight = 24 * widget.hourHeight;

    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        child: SizedBox(
          height: totalHeight,
          child: Stack(
            children: [
              for (var hour = 0; hour <= 24; hour++)
                Positioned(
                  left: 0,
                  top: hour * widget.hourHeight - _labelHeight / 2,
                  width: _labelWidth,
                  child: Text(
                    formatMinutes(hour * 60),
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              for (var hour = 0; hour <= 24; hour++)
                Positioned(
                  left: _labelWidth,
                  right: 0,
                  top: hour * widget.hourHeight,
                  child: Container(
                    height: 1,
                    color: hour % 6 == 0
                        ? scheme.outlineVariant
                        : scheme.surfaceContainerHighest,
                  ),
                ),
              if (widget.now != null)
                Positioned(
                  left: _labelWidth,
                  right: 0,
                  top: _nowY(widget.now!),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Expanded(
                        child: SizedBox(
                          height: 2,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: AppColors.coral),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              for (final block in widget.blocks)
                Positioned(
                  left: _labelWidth + 10,
                  right: 10,
                  top: block.startMinutes / 60 * widget.hourHeight + 2,
                  height: math.max(
                    block.durationMinutes / 60 * widget.hourHeight - 4,
                    14,
                  ),
                  child: _TimeBlockBar(block: block),
                ),
            ],
          ),
        ),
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
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: foreground.withValues(alpha: 0.35)),
      ),
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Text(
              block.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 18,
            child: Text(
              '${formatMinutes(block.startMinutes)}-'
              '${formatMinutes(block.endMinutes)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground.withValues(alpha: 0.8),
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'DayTimeline', size: Size(320, 480))
Widget dayTimelinePreview() => const DayTimeline(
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

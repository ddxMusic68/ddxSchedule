import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    this.selectedBlockId,
    this.selectedBlockIds,
    this.onBlockTap,
    this.onBlockLongPress,
    this.onDoubleTapAtMinutes,
    this.sleepStartMinutes,
    this.sleepEndMinutes,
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

  /// Id of the block to render highlighted, or null for none.
  final String? selectedBlockId;

  /// Set of block ids to render as selected in multi-select mode.
  final Set<String>? selectedBlockIds;

  /// Called when a block is tapped. When null blocks are not tappable.
  final ValueChanged<TimeBlock>? onBlockTap;

  /// Called when a block is long-pressed. When null long press is disabled.
  final ValueChanged<TimeBlock>? onBlockLongPress;

  /// Called when the user double-taps an empty area of the timeline.
  /// Passes the minutes-since-midnight at the tapped position.
  final ValueChanged<int>? onDoubleTapAtMinutes;

  /// When both are set, the timeline crops sleeping hours and only shows the
  /// awake window. [sleepStartMinutes] is bedtime, [sleepEndMinutes] is
  /// wake-up time (both minutes-since-midnight, crossing midnight).
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<DayTimeline> {
  static const double _zoomStep = 1.5;
  static const double _minZoom = 1.0;
  static const double _maxZoom = 8.0;

  final ScrollController _controller = ScrollController();
  double _zoom = 1.0;
  double _lastHourHeight = 0;
  Timer? _clockTimer;
  late DateTime _currentTime;

  DateTime? get _now => widget.now != null ? _currentTime : null;

  @override
  void initState() {
    super.initState();
    _currentTime = widget.now ?? DateTime.now();
    _startClock();
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNow());
  }

  void _startClock() {
    _clockTimer?.cancel();
    if (widget.now == null) return;
    _clockTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      setState(() => _currentTime = DateTime.now());
    });
  }

  @override
  void didUpdateWidget(DayTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.now != oldWidget.now) {
      _currentTime = widget.now ?? DateTime.now();
      _startClock();
      _jumpToNow();
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setZoom(double zoom) {
    final clamped = zoom.clamp(_minZoom, _maxZoom);
    if (clamped != _zoom) setState(() => _zoom = clamped);
  }

  void _applyZoomFactor(double factor) => _setZoom(_zoom * factor);

  bool get _hasSleep =>
      widget.sleepStartMinutes != null && widget.sleepEndMinutes != null;

  int get _awakeStart => widget.sleepEndMinutes ?? 0;
  int get _awakeEnd => widget.sleepStartMinutes ?? 1440;
  int get _awakeHours => (_awakeEnd - _awakeStart) ~/ 60;

  /// Converts real minutes (0–1439) to display Y offset. Returns null when
  /// the time falls outside the awake window.
  double? _displayY(int realMinutes, double hourHeight) {
    if (!_hasSleep) return realMinutes / 60 * hourHeight;
    if (realMinutes < _awakeStart || realMinutes >= _awakeEnd) return null;
    return (realMinutes - _awakeStart) / 60 * hourHeight;
  }

  void _jumpToNow() {
    if (widget.fitToHeight && _zoom <= 1.0) return;
    final now = _now;
    if (now == null || !_controller.hasClients) return;
    final hourHeight =
        _lastHourHeight > 0 ? _lastHourHeight : widget.hourHeight;
    final nowMinutes = now.hour * 60 + now.minute;
    final display = _displayY(nowMinutes, hourHeight);
    if (display == null) {
      // Now is during sleep — jump to the start of the awake window.
      final target = math.max(0.0, _displayY(_awakeStart, hourHeight)!);
      _controller.jumpTo(target);
      return;
    }
    final target = math.max(0.0, display - 2 * hourHeight);
    _controller.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    final totalHours = _hasSleep ? _awakeHours : 24;

    if (widget.fitToHeight) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final fitHourHeight =
              (constraints.maxHeight - 2 * _TimelineBody._verticalPadding) /
                  totalHours;
          final hourHeight = fitHourHeight * _zoom;
          _lastHourHeight = hourHeight;
          final labelMode = hourHeight >= 40
              ? _LabelMode.everyHour
              : _LabelMode.everyTwoHours;
          final contentHeight = math.max(
            totalHours * hourHeight + 2 * _TimelineBody._verticalPadding,
            constraints.maxHeight,
          );
          return _PointerZoomRegion(
            onZoomFactor: _applyZoomFactor,
            onWheelZoomFactor: _applyZoomFactor,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Scrollbar(
                    controller: _controller,
                    child: SingleChildScrollView(
                      controller: _controller,
                      child: SizedBox(
                        height: contentHeight,
                        child: _TimelineBody(
                          blocks: widget.blocks,
                          hourHeight: hourHeight,
                          now: _now,
                          labelMode: labelMode,
                          selectedBlockId: widget.selectedBlockId,
                          selectedBlockIds: widget.selectedBlockIds,
                          onBlockTap: widget.onBlockTap,
                          onBlockLongPress: widget.onBlockLongPress,
                          onDoubleTapAtMinutes: widget.onDoubleTapAtMinutes,
                          sleepStartMinutes: widget.sleepStartMinutes,
                          sleepEndMinutes: widget.sleepEndMinutes,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: _ZoomControls(
                    zoom: _zoom,
                    onZoomIn: () => _applyZoomFactor(_zoomStep),
                    onZoomOut: () => _applyZoomFactor(1 / _zoomStep),
                    onFit: () => _setZoom(1.0),
                  ),
                ),
              ],
            ),
          );
        }
      );
    }

    _lastHourHeight = widget.hourHeight;
    return Scrollbar(
      controller: _controller,
      child: SingleChildScrollView(
        controller: _controller,
        child: SizedBox(
          height: totalHours * widget.hourHeight,
          child: _TimelineBody(
            blocks: widget.blocks,
            hourHeight: widget.hourHeight,
            now: widget.now,
            labelMode: _LabelMode.everyHour,
            selectedBlockId: widget.selectedBlockId,
            selectedBlockIds: widget.selectedBlockIds,
            onBlockTap: widget.onBlockTap,
            onBlockLongPress: widget.onBlockLongPress,
            onDoubleTapAtMinutes: widget.onDoubleTapAtMinutes,
            sleepStartMinutes: widget.sleepStartMinutes,
            sleepEndMinutes: widget.sleepEndMinutes,
          ),
        ),
      ),
    );
  }
}

class _PointerZoomRegion extends StatefulWidget {
  const _PointerZoomRegion({
    required this.child,
    required this.onZoomFactor,
    required this.onWheelZoomFactor,
  });

  final Widget child;
  final ValueChanged<double> onZoomFactor;
  final ValueChanged<double> onWheelZoomFactor;

  @override
  State<_PointerZoomRegion> createState() => _PointerZoomRegionState();
}

class _PointerZoomRegionState extends State<_PointerZoomRegion> {
  final Map<int, Offset> _pointers = {};
  double? _startDistance;
  double _lastFactor = 1;

  double _distance() {
    final points = _pointers.values.toList();
    if (points.length < 2) return 0;
    return (points[0] - points[1]).distance;
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointers[event.pointer] = event.position;
    if (_pointers.length == 2) {
      _startDistance = _distance();
      _lastFactor = 1;
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.position;
    final start = _startDistance;
    if (start == null || start == 0 || _pointers.length < 2) return;
    final factor = _distance() / start;
    if (factor != _lastFactor) {
      widget.onZoomFactor(factor / _lastFactor);
      _lastFactor = factor;
    }
  }

  void _removePointer(int id) {
    _pointers.remove(id);
    if (_pointers.length < 2) {
      _startDistance = null;
      _lastFactor = 1;
    }
  }

  void _onPointerUp(PointerUpEvent event) => _removePointer(event.pointer);
  void _onPointerCancel(PointerCancelEvent event) =>
      _removePointer(event.pointer);

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!HardwareKeyboard.instance.isControlPressed &&
        !HardwareKeyboard.instance.isMetaPressed) {
      return;
    }
    final delta = event.scrollDelta.dy;
    if (delta == 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      widget.onWheelZoomFactor(math.pow(1.2, delta / 100).toDouble());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onPointerDown,
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      onPointerSignal: _onPointerSignal,
      child: widget.child,
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.zoom,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onFit,
  });

  final double zoom;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onFit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      elevation: 2,
      borderRadius: BorderRadius.circular(8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove, size: 18),
            tooltip: 'Zoom out',
            visualDensity: VisualDensity.compact,
            onPressed: onZoomOut,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '${zoom.toStringAsFixed(1)}x',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add, size: 18),
            tooltip: 'Zoom in',
            visualDensity: VisualDensity.compact,
            onPressed: onZoomIn,
          ),
          IconButton(
            icon: const Icon(Icons.fit_screen, size: 18),
            tooltip: 'Fit',
            visualDensity: VisualDensity.compact,
            onPressed: onFit,
          ),
        ],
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
    this.selectedBlockId,
    this.selectedBlockIds,
    this.onBlockTap,
    this.onBlockLongPress,
    this.onDoubleTapAtMinutes,
    this.sleepStartMinutes,
    this.sleepEndMinutes,
  });

  final List<TimeBlock> blocks;
  final double hourHeight;
  final DateTime? now;
  final _LabelMode labelMode;
  final String? selectedBlockId;
  final Set<String>? selectedBlockIds;
  final ValueChanged<TimeBlock>? onBlockTap;
  final ValueChanged<TimeBlock>? onBlockLongPress;
  final ValueChanged<int>? onDoubleTapAtMinutes;
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  bool get _hasSleep => sleepStartMinutes != null && sleepEndMinutes != null;

  /// Awake start in minutes (wake-up time).
  int get _awakeStart => sleepEndMinutes ?? 0;

  /// Awake end in minutes (bedtime).
  int get _awakeEnd => sleepStartMinutes ?? 1440;

  /// Number of awake hours to render.
  int get _awakeHours => (_awakeEnd - _awakeStart) ~/ 60;

  /// Converts real minutes (0–1439) to display Y offset. Returns null when
  /// the time falls outside the awake window.
  double? _displayY(int realMinutes) {
    if (!_hasSleep) return realMinutes / 60 * hourHeight;
    if (realMinutes < _awakeStart || realMinutes >= _awakeEnd) return null;
    return (realMinutes - _awakeStart) / 60 * hourHeight;
  }

  double _nowY(DateTime now) {
    final minutes = now.hour * 60 + now.minute;
    return _displayY(minutes) ?? 0;
  }

  bool get _isNowAwake {
    if (now == null) return false;
    final minutes = now!.hour * 60 + now!.minute;
    if (!_hasSleep) return true;
    return minutes >= _awakeStart && minutes < _awakeEnd;
  }

  /// Converts a display Y offset back to minutes-since-midnight.
  int _displayYToMinutes(double y) {
    final raw = (y / hourHeight * 60).round();
    if (!_hasSleep) return raw.clamp(0, 1439);
    return (raw + _awakeStart).clamp(0, 1439);
  }

  /// Returns true if the tap at [localY] lands on an existing block.
  bool _hitTestBlock(double localY) {
    final minutes = _displayYToMinutes(localY);
    for (final block in blocks) {
      if (minutes >= block.startMinutes && minutes < block.endMinutes) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalHours = _hasSleep ? _awakeHours : 24;
    final startHour = _hasSleep ? _awakeStart ~/ 60 : 0;

    final sorted = blocks.toList()..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _verticalPadding),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onDoubleTapDown: onDoubleTapAtMinutes != null
            ? (details) {
                final y = details.localPosition.dy - _verticalPadding;
                if (y < 0 || _hitTestBlock(y)) return;
                final minutes = _displayYToMinutes(y);
                onDoubleTapAtMinutes!(minutes);
              }
            : null,
        child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var hour = 0; hour <= totalHours; hour++)
            Positioned(
              left: 0,
              right: 0,
              top: hour * hourHeight,
              child: Container(
                height: 1,
                color: (startHour + hour) % 2 == 0
                    ? scheme.outlineVariant
                    : scheme.surfaceContainerHighest,
              ),
            ),
        for (var hour = 0; hour <= totalHours; hour++)
          if (labelMode == _LabelMode.everyHour || (startHour + hour) % 2 == 0)
            Positioned(
                left: 0,
                top: hour * hourHeight - _labelHeight / 2,
                width: _labelWidth,
              child: Text(
                formatAmPm((startHour + hour) * 60),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          if (now != null && _isNowAwake)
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
          for (final (index, block) in sorted.indexed)
            if (_displayY(block.startMinutes) != null)
              Positioned(
                left: _labelWidth + 8,
                right: 8,
                top: _displayY(block.startMinutes)! + 2,
                height: math.max(
                  block.durationMinutes / 60 * hourHeight - 4,
                  4,
                ),
                child: _TimeBlockBar(
                  block: block,
                  index: index,
                  selected: selectedBlockId == block.id ||
                      (selectedBlockIds?.contains(block.id) ?? false),
                  isCurrent: now != null &&
                      now!.hour * 60 + now!.minute >= block.startMinutes &&
                      now!.hour * 60 + now!.minute < block.endMinutes,
                  onTap: onBlockTap == null ? null : () => onBlockTap!(block),
                  onLongPress:
                      onBlockLongPress == null ? null : () => onBlockLongPress!(block),
                ),
              ),
        ],
        ),
      ),
    );
  }
}

class _TimeBlockBar extends StatelessWidget {
  const _TimeBlockBar({
    required this.block,
    required this.index,
    this.selected = false,
    this.isCurrent = false,
    this.onTap,
    this.onLongPress,
  });

  final TimeBlock block;
  final int index;
  final bool selected;
  final bool isCurrent;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final alternate = index.isOdd;
    final foreground = alternate
        ? scheme.onTertiaryContainer
        : scheme.onSecondaryContainer;
    return GestureDetector(
      key: ValueKey('time-block-${block.id}'),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: double.infinity,
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: alternate
              ? scheme.tertiaryContainer
              : scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isCurrent
                ? Colors.white
                : selected
                    ? scheme.primary
                    : foreground.withValues(alpha: 0.2),
            width: isCurrent || selected ? 2 : 1,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxHeight < 3) return const SizedBox.shrink();
            final showTime = constraints.maxHeight >= 34;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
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
                        '${formatTime(block.startMinutes)}-'
                        '${formatTime(block.endMinutes)}',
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
              ),
            );
          },
        ),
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
        ),
        TimeBlock(
          id: 'preview_2',
          name: 'Gym',
          startMinutes: 1080,
          endMinutes: 1200,
        ),
      ],
    );

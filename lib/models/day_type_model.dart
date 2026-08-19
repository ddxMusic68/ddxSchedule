import 'time_block_model.dart';

class DayType {
  const DayType({
    required this.id,
    required this.name,
    this.description = '',
    this.timeBlocks = const [],
    this.sleepStartMinutes,
    this.sleepEndMinutes,
  }) : assert(
          (sleepStartMinutes == null) == (sleepEndMinutes == null),
          'sleepStartMinutes and sleepEndMinutes must both be set or both be null',
        );

  final String id;
  final String name;
  final String description;
  final List<TimeBlock> timeBlocks;
  final int? sleepStartMinutes;
  final int? sleepEndMinutes;

  bool get hasSleepSchedule =>
      sleepStartMinutes != null && sleepEndMinutes != null;

  /// When the awake period begins (i.e. wake-up time).
  int get awakeStartMinutes => sleepEndMinutes!;

  /// When the awake period ends (i.e. bedtime).
  int get awakeEndMinutes => sleepStartMinutes!;

  /// Duration of the awake window in minutes.
  int get awakeDurationMinutes => awakeEndMinutes - awakeStartMinutes;

  /// Returns true if [block] falls outside the awake window.
  bool blockOverlapsSleep(TimeBlock block) {
    if (!hasSleepSchedule) return false;
    return block.startMinutes < awakeStartMinutes ||
        block.endMinutes > awakeEndMinutes;
  }

  DayType copyWith({
    String? id,
    String? name,
    String? description,
    List<TimeBlock>? timeBlocks,
    int? sleepStartMinutes,
    int? sleepEndMinutes,
    bool clearSleep = false,
  }) {
    return DayType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      timeBlocks: timeBlocks ?? this.timeBlocks,
      sleepStartMinutes:
          clearSleep ? null : (sleepStartMinutes ?? this.sleepStartMinutes),
      sleepEndMinutes:
          clearSleep ? null : (sleepEndMinutes ?? this.sleepEndMinutes),
    );
  }

  bool hasOverlappingBlocks() {
    final sorted = [...timeBlocks]
      ..sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    for (var i = 0; i < sorted.length - 1; i++) {
      if (sorted[i].overlapsWith(sorted[i + 1])) return true;
    }
    return false;
  }

  factory DayType.fromJson(Map<String, dynamic> json) {
    return DayType(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      timeBlocks: (json['timeBlocks'] as List<dynamic>? ?? [])
          .map((e) => TimeBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
      sleepStartMinutes: json['sleepStartMinutes'] as int?,
      sleepEndMinutes: json['sleepEndMinutes'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'timeBlocks': timeBlocks.map((e) => e.toJson()).toList(),
      if (sleepStartMinutes != null) 'sleepStartMinutes': sleepStartMinutes,
      if (sleepEndMinutes != null) 'sleepEndMinutes': sleepEndMinutes,
    };
  }
}

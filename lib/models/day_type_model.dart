import 'package:flutter/material.dart';
import 'time_block_model.dart';

class DayType {
  const DayType({
    required this.id,
    required this.name,
    required this.color,
    this.description = '',
    this.timeBlocks = const [],
  });

  final String id;
  final String name;
  final String description;
  final Color color;
  final List<TimeBlock> timeBlocks;

  DayType copyWith({
    String? id,
    String? name,
    String? description,
    Color? color,
    List<TimeBlock>? timeBlocks,
  }) {
    return DayType(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      color: color ?? this.color,
      timeBlocks: timeBlocks ?? this.timeBlocks,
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
      color: Color(json['color'] as int),
      timeBlocks: (json['timeBlocks'] as List<dynamic>? ?? [])
          .map((e) => TimeBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color.toARGB32(),
      'timeBlocks': timeBlocks.map((e) => e.toJson()).toList(),
    };
  }
}

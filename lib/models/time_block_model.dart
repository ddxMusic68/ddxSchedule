import 'package:flutter/material.dart';

class TimeBlock {
  const TimeBlock({
    required this.id,
    required this.name,
    required this.startMinutes,
    required this.endMinutes,
    required this.color,
    this.description = '',
  })  : assert(startMinutes >= 0 && startMinutes < 1440),
        assert(endMinutes > startMinutes && endMinutes <= 1440);

  final String id;
  final String name;
  final String description;
  final int startMinutes;
  final int endMinutes;
  final Color color;

  int get durationMinutes => endMinutes - startMinutes;

  TimeBlock copyWith({
    String? id,
    String? name,
    String? description,
    int? startMinutes,
    int? endMinutes,
    Color? color,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      color: color ?? this.color,
    );
  }

  bool overlapsWith(TimeBlock other) {
    return startMinutes < other.endMinutes && other.startMinutes < endMinutes;
  }

  factory TimeBlock.fromJson(Map<String, dynamic> json) {
    return TimeBlock(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      startMinutes: json['startMinutes'] as int,
      endMinutes: json['endMinutes'] as int,
      color: Color(json['color'] as int),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'startMinutes': startMinutes,
      'endMinutes': endMinutes,
      'color': color.toARGB32(),
    };
  }
}

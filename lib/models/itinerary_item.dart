import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum ItineraryCategory {
  transportation(
    key: 'transportation',
    label: '交通',
    icon: Icons.directions_car,
  ),
  attraction(key: 'attraction', label: '景点', icon: Icons.camera_alt),
  dining(key: 'dining', label: '餐饮', icon: Icons.restaurant),
  accommodation(key: 'accommodation', label: '住宿', icon: Icons.bed),
  shopping(key: 'shopping', label: '购物', icon: Icons.shopping_bag),
  other(key: 'other', label: '其他', icon: Icons.more_horiz);

  final String key;
  final String label;
  final IconData icon;

  const ItineraryCategory({
    required this.key,
    required this.label,
    required this.icon,
  });

  static ItineraryCategory fromString(String value) {
    return ItineraryCategory.values.firstWhere(
      (category) => category.key == value || category.label == value,
      orElse: () => ItineraryCategory.other,
    );
  }
}

class ItineraryItem {
  final String id;
  final String tripId;
  final String title;
  final ItineraryCategory category;
  final DateTime startTime;
  final DateTime? endTime;
  final String? location;
  final String? notes;
  final String? urlString;
  final int? reminderMinutesBefore;
  final int sortOrder;
  final DateTime createdAt;

  ItineraryItem({
    required this.id,
    required this.tripId,
    required this.title,
    required this.category,
    required this.startTime,
    this.endTime,
    this.location,
    this.notes,
    this.urlString,
    this.reminderMinutesBefore,
    this.sortOrder = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get timeString {
    final format = DateFormat('HH:mm');
    final start = format.format(startTime);
    if (endTime == null) return start;
    return '$start - ${format.format(endTime!)}';
  }

  bool get isCurrent {
    final now = DateTime.now();
    if (endTime != null) {
      return !now.isBefore(startTime) && now.isBefore(endTime!);
    }
    return now.year == startTime.year &&
        now.month == startTime.month &&
        now.day == startTime.day &&
        now.hour == startTime.hour;
  }

  factory ItineraryItem.fromMap(Map<String, dynamic> map) {
    return ItineraryItem(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      title: map['title'] as String,
      category: ItineraryCategory.fromString(map['category'] as String),
      startTime: DateTime.parse(map['start_time'] as String),
      endTime:
          map['end_time'] == null
              ? null
              : DateTime.parse(map['end_time'] as String),
      location: map['location'] as String?,
      notes: map['notes'] as String?,
      urlString: map['url_string'] as String?,
      reminderMinutesBefore: map['reminder_minutes'] as int?,
      sortOrder: map['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'title': title,
      'category': category.key,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'location': location,
      'notes': notes,
      'url_string': urlString,
      'reminder_minutes': reminderMinutesBefore,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

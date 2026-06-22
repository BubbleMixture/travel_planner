import 'package:flutter/material.dart';

enum PackingCategory {
  documents(key: 'documents', label: '证件', icon: Icons.description),
  finance(key: 'finance', label: '财务', icon: Icons.credit_card),
  clothing(key: 'clothing', label: '衣物', icon: Icons.checkroom),
  electronics(key: 'electronics', label: '电子', icon: Icons.phone_android),
  daily(key: 'daily', label: '日用', icon: Icons.water_drop),
  medical(key: 'medical', label: '药品', icon: Icons.medical_services),
  other(key: 'other', label: '其他', icon: Icons.more_horiz);

  final String key;
  final String label;
  final IconData icon;

  const PackingCategory({
    required this.key,
    required this.label,
    required this.icon,
  });

  static PackingCategory fromString(String value) {
    return PackingCategory.values.firstWhere(
      (category) => category.key == value || category.label == value,
      orElse: () => PackingCategory.other,
    );
  }
}

class PackingItem {
  final String id;
  final String tripId;
  final String name;
  final PackingCategory category;
  final bool isCompleted;
  final bool isRecommended;
  final int sortOrder;
  final DateTime createdAt;

  PackingItem({
    required this.id,
    required this.tripId,
    required this.name,
    required this.category,
    this.isCompleted = false,
    this.isRecommended = false,
    this.sortOrder = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  PackingItem copyWith({bool? isCompleted}) {
    return PackingItem(
      id: id,
      tripId: tripId,
      name: name,
      category: category,
      isCompleted: isCompleted ?? this.isCompleted,
      isRecommended: isRecommended,
      sortOrder: sortOrder,
      createdAt: createdAt,
    );
  }

  factory PackingItem.fromMap(Map<String, dynamic> map) {
    return PackingItem(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      name: map['name'] as String,
      category: PackingCategory.fromString(map['category'] as String),
      isCompleted: (map['is_completed'] as int?) == 1,
      isRecommended: (map['is_recommended'] as int?) == 1,
      sortOrder: map['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'name': name,
      'category': category.key,
      'is_completed': isCompleted ? 1 : 0,
      'is_recommended': isRecommended ? 1 : 0,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class PackingTemplate {
  static List<(String, PackingCategory)> generate(int durationDays) {
    final clothingCount = (durationDays + 1).clamp(2, 10);
    return [
      ('护照', PackingCategory.documents),
      ('签证', PackingCategory.documents),
      ('身份证', PackingCategory.documents),
      ('驾照/国际驾照翻译件', PackingCategory.documents),
      ('当地货币现金', PackingCategory.finance),
      ('信用卡', PackingCategory.finance),
      ('银联卡', PackingCategory.finance),
      ('手机', PackingCategory.electronics),
      ('充电器', PackingCategory.electronics),
      ('转换插头', PackingCategory.electronics),
      ('充电宝', PackingCategory.electronics),
      ('相机', PackingCategory.electronics),
      ('内衣 $clothingCount 套', PackingCategory.clothing),
      ('袜子 $clothingCount 双', PackingCategory.clothing),
      ('换洗衣物 ${durationDays.clamp(1, 7)} 套', PackingCategory.clothing),
      ('薄外套/保暖衣物', PackingCategory.clothing),
      ('洗漱用品', PackingCategory.daily),
      ('防晒', PackingCategory.daily),
      ('雨伞', PackingCategory.daily),
      ('常用药品', PackingCategory.medical),
      ('创可贴', PackingCategory.medical),
    ];
  }
}

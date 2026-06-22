import 'package:flutter/material.dart';

enum BudgetCategory {
  accommodation(key: 'accommodation', label: '住宿', icon: Icons.bed),
  transportation(key: 'transportation', label: '交通', icon: Icons.flight),
  dining(key: 'dining', label: '餐饮', icon: Icons.restaurant),
  tickets(key: 'tickets', label: '门票', icon: Icons.confirmation_number),
  shopping(key: 'shopping', label: '购物', icon: Icons.shopping_bag),
  other(key: 'other', label: '其他', icon: Icons.more_horiz);

  final String key;
  final String label;
  final IconData icon;

  const BudgetCategory({
    required this.key,
    required this.label,
    required this.icon,
  });

  static BudgetCategory fromString(String value) {
    return BudgetCategory.values.firstWhere(
      (category) => category.key == value || category.label == value,
      orElse: () => BudgetCategory.other,
    );
  }
}

class BudgetItem {
  final String id;
  final String tripId;
  final String title;
  final double amount;
  final String currency;
  final BudgetCategory category;
  final DateTime date;
  final String? notes;
  final DateTime createdAt;

  BudgetItem({
    required this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    this.notes,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory BudgetItem.fromMap(Map<String, dynamic> map) {
    return BudgetItem(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: map['currency'] as String,
      category: BudgetCategory.fromString(map['category'] as String),
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'title': title,
      'amount': amount,
      'currency': currency,
      'category': category.key,
      'date': date.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

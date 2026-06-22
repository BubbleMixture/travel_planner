class Trip {
  final String id;
  final String name;
  final List<String> destinations;
  final DateTime startDate;
  final DateTime endDate;
  final String timeZoneIdentifier;
  final double totalBudget;
  final String budgetCurrency;
  final DateTime createdAt;
  final DateTime updatedAt;

  Trip({
    required this.id,
    required this.name,
    required this.destinations,
    required this.startDate,
    required this.endDate,
    this.timeZoneIdentifier = 'Asia/Shanghai',
    this.totalBudget = 0,
    this.budgetCurrency = 'CNY',
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  int get durationDays => endDate.difference(startDate).inDays + 1;

  bool get isActive {
    final today = DateTime.now();
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day, 23, 59);
    return !today.isBefore(start) && !today.isAfter(end);
  }

  bool get isUpcoming => startDate.isAfter(DateTime.now());

  Trip copyWith({
    String? name,
    List<String>? destinations,
    DateTime? startDate,
    DateTime? endDate,
    String? timeZoneIdentifier,
    double? totalBudget,
    String? budgetCurrency,
  }) {
    return Trip(
      id: id,
      name: name ?? this.name,
      destinations: destinations ?? this.destinations,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      timeZoneIdentifier: timeZoneIdentifier ?? this.timeZoneIdentifier,
      totalBudget: totalBudget ?? this.totalBudget,
      budgetCurrency: budgetCurrency ?? this.budgetCurrency,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    return Trip(
      id: map['id'] as String,
      name: map['name'] as String,
      destinations:
          (map['destinations'] as String)
              .split('|')
              .where((value) => value.trim().isNotEmpty)
              .toList(),
      startDate: DateTime.parse(map['start_date'] as String),
      endDate: DateTime.parse(map['end_date'] as String),
      timeZoneIdentifier: map['timezone'] as String? ?? 'Asia/Shanghai',
      totalBudget: (map['total_budget'] as num?)?.toDouble() ?? 0,
      budgetCurrency: map['budget_currency'] as String? ?? 'CNY',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'destinations': destinations.join('|'),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'timezone': timeZoneIdentifier,
      'total_budget': totalBudget,
      'budget_currency': budgetCurrency,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

import 'package:flutter/foundation.dart';
import 'package:travel_planner/database/database_helper.dart';
import 'package:travel_planner/models/budget_item.dart';
import 'package:travel_planner/models/itinerary_item.dart';
import 'package:travel_planner/models/packing_item.dart';
import 'package:travel_planner/models/travel_document.dart';
import 'package:uuid/uuid.dart';

class TripDetailProvider extends ChangeNotifier {
  final String tripId;
  final _uuid = const Uuid();

  List<ItineraryItem> _itineraryItems = [];
  List<BudgetItem> _budgetItems = [];
  List<PackingItem> _packingItems = [];
  List<TravelDocument> _documents = [];

  TripDetailProvider(this.tripId);

  List<ItineraryItem> get itineraryItems => List.unmodifiable(_itineraryItems);
  List<BudgetItem> get budgetItems => List.unmodifiable(_budgetItems);
  List<PackingItem> get packingItems => List.unmodifiable(_packingItems);
  List<TravelDocument> get documents => List.unmodifiable(_documents);

  double get totalSpent =>
      _budgetItems.fold(0, (sum, item) => sum + item.amount);

  Map<BudgetCategory, double> get budgetByCategory {
    final result = <BudgetCategory, double>{};
    for (final item in _budgetItems) {
      result[item.category] = (result[item.category] ?? 0) + item.amount;
    }
    return result;
  }

  Future<void> loadAll() async {
    final db = await DatabaseHelper.instance.database;

    final itineraryMaps = await db.query(
      'itinerary_items',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'start_time ASC',
    );
    _itineraryItems = itineraryMaps.map(ItineraryItem.fromMap).toList();

    final budgetMaps = await db.query(
      'budget_items',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'date DESC, created_at DESC',
    );
    _budgetItems = budgetMaps.map(BudgetItem.fromMap).toList();

    final packingMaps = await db.query(
      'packing_items',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'is_completed ASC, sort_order ASC',
    );
    _packingItems = packingMaps.map(PackingItem.fromMap).toList();

    final documentMaps = await db.query(
      'travel_documents',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'created_at DESC',
    );
    _documents = documentMaps.map(TravelDocument.fromMap).toList();

    notifyListeners();
  }

  List<ItineraryItem> getItemsForDay(DateTime date) {
    return _itineraryItems.where((item) {
      return item.startTime.year == date.year &&
          item.startTime.month == date.month &&
          item.startTime.day == date.day;
    }).toList();
  }

  Future<void> addItineraryItem({
    required String title,
    required ItineraryCategory category,
    required DateTime startTime,
    DateTime? endTime,
    String? location,
    String? notes,
    String? urlString,
    int? reminderMinutesBefore,
  }) async {
    final item = ItineraryItem(
      id: _uuid.v4(),
      tripId: tripId,
      title: title.trim(),
      category: category,
      startTime: startTime,
      endTime: endTime,
      location: _blankToNull(location),
      notes: _blankToNull(notes),
      urlString: _blankToNull(urlString),
      reminderMinutesBefore: reminderMinutesBefore,
      sortOrder: _itineraryItems.length,
    );

    final db = await DatabaseHelper.instance.database;
    await db.insert('itinerary_items', item.toMap());
    _itineraryItems.add(item);
    _itineraryItems.sort((a, b) => a.startTime.compareTo(b.startTime));
    notifyListeners();
  }

  Future<void> updateItineraryItem({
    required String id,
    required String title,
    required ItineraryCategory category,
    required DateTime startTime,
    DateTime? endTime,
    String? location,
    String? notes,
    String? urlString,
    int? reminderMinutesBefore,
  }) async {
    final index = _itineraryItems.indexWhere((item) => item.id == id);
    if (index < 0) return;

    final updated = ItineraryItem(
      id: id,
      tripId: tripId,
      title: title.trim(),
      category: category,
      startTime: startTime,
      endTime: endTime,
      location: _blankToNull(location),
      notes: _blankToNull(notes),
      urlString: _blankToNull(urlString),
      reminderMinutesBefore: reminderMinutesBefore,
      sortOrder: _itineraryItems[index].sortOrder,
      createdAt: _itineraryItems[index].createdAt,
    );

    final db = await DatabaseHelper.instance.database;
    await db.update(
      'itinerary_items',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    _itineraryItems[index] = updated;
    _itineraryItems.sort((a, b) => a.startTime.compareTo(b.startTime));
    notifyListeners();
  }

  Future<void> deleteItineraryItem(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('itinerary_items', where: 'id = ?', whereArgs: [id]);
    _itineraryItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> addBudgetItem({
    required String title,
    required double amount,
    required String currency,
    required BudgetCategory category,
    required DateTime date,
    String? notes,
  }) async {
    final item = BudgetItem(
      id: _uuid.v4(),
      tripId: tripId,
      title: title.trim(),
      amount: amount,
      currency: currency,
      category: category,
      date: date,
      notes: _blankToNull(notes),
    );

    final db = await DatabaseHelper.instance.database;
    await db.insert('budget_items', item.toMap());
    _budgetItems.insert(0, item);
    notifyListeners();
  }

  Future<void> deleteBudgetItem(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('budget_items', where: 'id = ?', whereArgs: [id]);
    _budgetItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> addPackingItem({
    required String name,
    required PackingCategory category,
    bool isRecommended = false,
  }) async {
    final item = PackingItem(
      id: _uuid.v4(),
      tripId: tripId,
      name: name.trim(),
      category: category,
      isRecommended: isRecommended,
      sortOrder: _packingItems.length,
    );

    final db = await DatabaseHelper.instance.database;
    await db.insert('packing_items', item.toMap());
    _packingItems.add(item);
    notifyListeners();
  }

  Future<void> togglePackingItem(String id) async {
    final index = _packingItems.indexWhere((item) => item.id == id);
    if (index < 0) return;

    final updated = _packingItems[index].copyWith(
      isCompleted: !_packingItems[index].isCompleted,
    );
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'packing_items',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [id],
    );
    _packingItems[index] = updated;
    _packingItems.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    notifyListeners();
  }

  Future<void> deletePackingItem(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('packing_items', where: 'id = ?', whereArgs: [id]);
    _packingItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> generateDefaultPackingList(int durationDays) async {
    if (_packingItems.any((item) => item.isRecommended)) return;

    final db = await DatabaseHelper.instance.database;
    final templates = PackingTemplate.generate(durationDays);
    for (var index = 0; index < templates.length; index++) {
      final template = templates[index];
      final item = PackingItem(
        id: _uuid.v4(),
        tripId: tripId,
        name: template.$1,
        category: template.$2,
        isRecommended: true,
        sortOrder: _packingItems.length + index,
      );
      await db.insert('packing_items', item.toMap());
      _packingItems.add(item);
    }
    notifyListeners();
  }

  Future<void> addDocument({
    required String title,
    required DocumentType docType,
    String? filePath,
    String? urlString,
    String? notes,
  }) async {
    final document = TravelDocument(
      id: _uuid.v4(),
      tripId: tripId,
      title: title.trim(),
      documentType: docType,
      filePath: _blankToNull(filePath),
      urlString: _blankToNull(urlString),
      notes: _blankToNull(notes),
    );

    final db = await DatabaseHelper.instance.database;
    await db.insert('travel_documents', document.toMap());
    _documents.insert(0, document);
    notifyListeners();
  }

  Future<void> deleteDocument(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('travel_documents', where: 'id = ?', whereArgs: [id]);
    _documents.removeWhere((document) => document.id == id);
    notifyListeners();
  }

  String? _blankToNull(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }
}

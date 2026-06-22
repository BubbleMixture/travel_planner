import 'package:flutter/foundation.dart';
import 'package:travel_planner/database/database_helper.dart';
import 'package:travel_planner/models/trip.dart';
import 'package:uuid/uuid.dart';

class TripProvider extends ChangeNotifier {
  final _uuid = const Uuid();
  List<Trip> _trips = [];
  bool _isLoading = false;

  List<Trip> get trips => List.unmodifiable(_trips);
  bool get isLoading => _isLoading;

  Future<void> loadTrips() async {
    _isLoading = true;
    notifyListeners();

    final db = await DatabaseHelper.instance.database;
    final maps = await db.query('trips', orderBy: 'start_date ASC');
    _trips = maps.map(Trip.fromMap).toList();

    _isLoading = false;
    notifyListeners();
  }

  Trip? getTrip(String id) {
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    return null;
  }

  Future<Trip> addTrip({
    required String name,
    required List<String> destinations,
    required DateTime startDate,
    required DateTime endDate,
    required String timeZoneIdentifier,
    double totalBudget = 0,
    String budgetCurrency = 'CNY',
  }) async {
    final trip = Trip(
      id: _uuid.v4(),
      name: name.trim(),
      destinations: destinations.map((value) => value.trim()).toList(),
      startDate: startDate,
      endDate: endDate,
      timeZoneIdentifier: timeZoneIdentifier,
      totalBudget: totalBudget,
      budgetCurrency: budgetCurrency,
    );

    final db = await DatabaseHelper.instance.database;
    await db.insert('trips', trip.toMap());
    _trips.add(trip);
    _sortTrips();
    notifyListeners();
    return trip;
  }

  Future<void> updateTrip(Trip trip) async {
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
    final index = _trips.indexWhere((item) => item.id == trip.id);
    if (index >= 0) _trips[index] = trip;
    _sortTrips();
    notifyListeners();
  }

  Future<void> deleteTrip(String id) async {
    final db = await DatabaseHelper.instance.database;
    await db.delete('itinerary_items', where: 'trip_id = ?', whereArgs: [id]);
    await db.delete('budget_items', where: 'trip_id = ?', whereArgs: [id]);
    await db.delete('packing_items', where: 'trip_id = ?', whereArgs: [id]);
    await db.delete('travel_documents', where: 'trip_id = ?', whereArgs: [id]);
    await db.delete('trips', where: 'id = ?', whereArgs: [id]);

    _trips.removeWhere((trip) => trip.id == id);
    notifyListeners();
  }

  void _sortTrips() {
    _trips.sort((a, b) => a.startDate.compareTo(b.startDate));
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/food_item_model.dart';
import '../models/food_log_model.dart';
import '../models/workout_log_model.dart';
import '../models/weight_log_model.dart';
import '../services/firestore_service.dart';
import '../services/food_catalog_seed.dart';

/// Holds real-time Firestore streams and daily/weekly aggregations for food, workout, and weight logs.
class TrackerProvider extends ChangeNotifier {
  final FirestoreService _firestore = FirestoreService();

  String? _uid;
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  bool _disposed = false;

  List<FoodItemModel> _foodCatalog = [];
  List<FoodLogModel> _allFoodLogs = [];
  List<WorkoutLogModel> _allWorkoutLogs = [];
  List<WeightLogModel> _weightLogs = [];

  StreamSubscription<List<FoodItemModel>>? _catalogSub;
  StreamSubscription<List<FoodLogModel>>? _foodSub;
  StreamSubscription<List<WorkoutLogModel>>? _workoutSub;
  StreamSubscription<List<WeightLogModel>>? _weightSub;

  String get selectedDate => _selectedDate;
  List<FoodItemModel> get foodCatalog =>
      _foodCatalog.isNotEmpty ? _foodCatalog : FoodCatalogSeed.defaultFoods;
  List<FoodLogModel> get allFoodLogs => _allFoodLogs;
  List<WorkoutLogModel> get allWorkoutLogs => _allWorkoutLogs;
  List<WeightLogModel> get weightLogs => _weightLogs;

  List<FoodLogModel> get foodLogsForSelectedDate =>
      _allFoodLogs.where((e) => e.date == _selectedDate).toList();

  List<WorkoutLogModel> get workoutLogsForSelectedDate =>
      _allWorkoutLogs.where((e) => e.date == _selectedDate).toList();

  double get totalFoodCaloriesForSelectedDate =>
      foodLogsForSelectedDate.fold(0.0, (sum, item) => sum + item.calories);

  double get totalWorkoutCaloriesForSelectedDate =>
      workoutLogsForSelectedDate.fold(0.0, (sum, item) => sum + item.caloriesBurned);

  double get netCaloriesForSelectedDate =>
      totalFoodCaloriesForSelectedDate - totalWorkoutCaloriesForSelectedDate;

  Map<String, double> get mealBreakdownForSelectedDate {
    final map = <String, double>{
      'breakfast': 0,
      'lunch': 0,
      'dinner': 0,
      'snack': 0,
    };
    for (final item in foodLogsForSelectedDate) {
      map[item.mealType] = (map[item.mealType] ?? 0) + item.calories;
    }
    return map;
  }

  /// Returns the last 7 days (oldest to newest) with intake and burned totals.
  List<DailyCalorieSummary> get last7DaysSummary {
    final now = DateTime.now();
    final List<DailyCalorieSummary> result = [];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(day);
      final label = DateFormat('E').format(day);
      final intake = _allFoodLogs
          .where((f) => f.date == dateStr)
          .fold(0.0, (s, f) => s + f.calories);
      final burned = _allWorkoutLogs
          .where((w) => w.date == dateStr)
          .fold(0.0, (s, w) => s + w.caloriesBurned);
      result.add(DailyCalorieSummary(
        date: dateStr,
        label: label,
        intake: intake,
        burned: burned,
      ));
    }
    return result;
  }

  void bindUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _cancelSubs();
    if (uid == null) {
      _foodCatalog = [];
      _allFoodLogs = [];
      _allWorkoutLogs = [];
      _weightLogs = [];
      // Defer notification so we never call notifyListeners() synchronously
      // inside ChangeNotifierProxyProvider.update during widget build/unmount.
      Future.microtask(() {
        if (!_disposed) notifyListeners();
      });
      return;
    }

    _firestore.seedDefaultFoodsIfEmpty();
    _catalogSub = _firestore.foodsCatalogStream().listen((data) {
      _foodCatalog = data;
      if (!_disposed) notifyListeners();
    });
    _foodSub = _firestore.foodLogsStream(uid).listen((data) {
      _allFoodLogs = data;
      if (!_disposed) notifyListeners();
    });
    _workoutSub = _firestore.workoutLogsStream(uid).listen((data) {
      _allWorkoutLogs = data;
      if (!_disposed) notifyListeners();
    });
    _weightSub = _firestore.weightLogsStream(uid).listen((data) {
      _weightLogs = data;
      if (!_disposed) notifyListeners();
    });
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = DateFormat('yyyy-MM-dd').format(date);
    notifyListeners();
  }

  // ==================== FOOD CRUD ====================

  Future<void> addFood({
    required String foodName,
    required String mealType,
    required double calories,
    String? date,
  }) async {
    if (_uid == null) return;
    final log = FoodLogModel(
      logId: _firestore.newFoodLogId(),
      uid: _uid!,
      foodName: foodName,
      mealType: mealType,
      calories: calories,
      date: date ?? _selectedDate,
      createdAt: DateTime.now(),
    );
    await _firestore.addFoodLog(log);
  }

  Future<void> updateFood(FoodLogModel log) async {
    await _firestore.updateFoodLog(log);
  }

  Future<void> deleteFood(String logId) async {
    await _firestore.deleteFoodLog(logId);
  }

  // ==================== WORKOUT CRUD ====================

  Future<void> addWorkout({
    required String activityName,
    required int durationMin,
    required double caloriesBurned,
    String? date,
  }) async {
    if (_uid == null) return;
    final log = WorkoutLogModel(
      workoutId: _firestore.newWorkoutLogId(),
      uid: _uid!,
      activityName: activityName,
      durationMin: durationMin,
      caloriesBurned: caloriesBurned,
      date: date ?? _selectedDate,
      createdAt: DateTime.now(),
    );
    await _firestore.addWorkoutLog(log);
  }

  Future<void> updateWorkout(WorkoutLogModel log) async {
    await _firestore.updateWorkoutLog(log);
  }

  Future<void> deleteWorkout(String workoutId) async {
    await _firestore.deleteWorkoutLog(workoutId);
  }

  // ==================== WEIGHT LOG CRUD ====================

  Future<void> addWeightLog({
    required double weight,
    required double bmi,
    String? date,
  }) async {
    if (_uid == null) return;
    final log = WeightLogModel(
      weightId: _firestore.newWeightLogId(),
      uid: _uid!,
      weight: weight,
      bmi: double.parse(bmi.toStringAsFixed(1)),
      date: date ?? DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    await _firestore.addWeightLog(log);
  }

  Future<void> deleteWeightLog(String weightId) async {
    await _firestore.deleteWeightLog(weightId);
  }

  void _cancelSubs() {
    _catalogSub?.cancel();
    _foodSub?.cancel();
    _workoutSub?.cancel();
    _weightSub?.cancel();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelSubs();
    super.dispose();
  }
}

class DailyCalorieSummary {
  final String date;
  final String label;
  final double intake;
  final double burned;

  const DailyCalorieSummary({
    required this.date,
    required this.label,
    required this.intake,
    required this.burned,
  });
}

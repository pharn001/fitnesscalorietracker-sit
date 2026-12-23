import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/food_item_model.dart';
import '../models/food_log_model.dart';
import '../models/workout_log_model.dart';
import '../models/weight_log_model.dart';
import 'food_catalog_seed.dart';

/// Cloud Firestore CRUD service for users, foods, food_logs, workout_logs, and weight_logs.
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _foods => _db.collection('foods');
  CollectionReference<Map<String, dynamic>> get _foodLogs => _db.collection('food_logs');
  CollectionReference<Map<String, dynamic>> get _workoutLogs => _db.collection('workout_logs');
  CollectionReference<Map<String, dynamic>> get _weightLogs => _db.collection('weight_logs');

  // ==================== USERS ====================

  Future<void> createUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!);
  }

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.uid).update(user.toMap());
  }

  Stream<UserModel?> userStream(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserModel.fromMap(doc.data()!);
    });
  }

  // ==================== FOOD CATALOG ====================

  /// Seeds international & local foods into the `foods` collection if empty.
  Future<void> seedDefaultFoodsIfEmpty() async {
    try {
      final existing = await _foods.limit(1).get();
      if (existing.docs.isNotEmpty) return;

      final batch = _db.batch();
      for (final item in FoodCatalogSeed.defaultFoods) {
        batch.set(_foods.doc(item.id), item.toMap());
      }
      await batch.commit();
    } catch (_) {
      // Ignore if offline or permissions prevent seeding; UI falls back to local seed.
    }
  }

  Stream<List<FoodItemModel>> foodsCatalogStream() {
    return _foods.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => FoodItemModel.fromMap(doc.data(), docId: doc.id))
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  // ==================== FOOD LOGS ====================

  String newFoodLogId() => _foodLogs.doc().id;

  Future<void> addFoodLog(FoodLogModel log) async {
    await _foodLogs.doc(log.logId).set(log.toMap());
  }

  Future<void> updateFoodLog(FoodLogModel log) async {
    await _foodLogs.doc(log.logId).update(log.toMap());
  }

  Future<void> deleteFoodLog(String logId) async {
    await _foodLogs.doc(logId).delete();
  }

  Stream<List<FoodLogModel>> foodLogsStream(String uid) {
    return _foodLogs.where('uid', isEqualTo: uid).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => FoodLogModel.fromMap(doc.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // ==================== WORKOUT LOGS ====================

  String newWorkoutLogId() => _workoutLogs.doc().id;

  Future<void> addWorkoutLog(WorkoutLogModel log) async {
    await _workoutLogs.doc(log.workoutId).set(log.toMap());
  }

  Future<void> updateWorkoutLog(WorkoutLogModel log) async {
    await _workoutLogs.doc(log.workoutId).update(log.toMap());
  }

  Future<void> deleteWorkoutLog(String workoutId) async {
    await _workoutLogs.doc(workoutId).delete();
  }

  Stream<List<WorkoutLogModel>> workoutLogsStream(String uid) {
    return _workoutLogs.where('uid', isEqualTo: uid).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => WorkoutLogModel.fromMap(doc.data()))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  // ==================== WEIGHT LOGS ====================

  String newWeightLogId() => _weightLogs.doc().id;

  Future<void> addWeightLog(WeightLogModel log) async {
    await _weightLogs.doc(log.weightId).set(log.toMap());
  }

  Future<void> deleteWeightLog(String weightId) async {
    await _weightLogs.doc(weightId).delete();
  }

  Stream<List<WeightLogModel>> weightLogsStream(String uid) {
    return _weightLogs.where('uid', isEqualTo: uid).snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => WeightLogModel.fromMap(doc.data()))
          .toList();
      list.sort((a, b) => a.date.compareTo(b.date));
      return list;
    });
  }
}

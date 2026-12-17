import 'package:cloud_firestore/cloud_firestore.dart';

/// Food intake log model matching the `food_logs` Firestore collection.
class FoodLogModel {
  final String logId;
  final String uid;
  final String foodName;
  final String mealType; // 'breakfast', 'lunch', 'dinner', 'snack'
  final double calories;
  final String date; // YYYY-MM-DD
  final DateTime createdAt;

  const FoodLogModel({
    required this.logId,
    required this.uid,
    required this.foodName,
    required this.mealType,
    required this.calories,
    required this.date,
    required this.createdAt,
  });

  factory FoodLogModel.fromMap(Map<String, dynamic> map) {
    return FoodLogModel(
      logId: map['log_id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      foodName: map['food_name'] as String? ?? '',
      mealType: map['meal_type'] as String? ?? 'breakfast',
      calories: (map['calories'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] as String? ?? '',
      createdAt: (map['created_at'] is Timestamp)
          ? (map['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'log_id': logId,
      'uid': uid,
      'food_name': foodName,
      'meal_type': mealType,
      'calories': calories,
      'date': date,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  FoodLogModel copyWith({
    String? foodName,
    String? mealType,
    double? calories,
    String? date,
  }) {
    return FoodLogModel(
      logId: logId,
      uid: uid,
      foodName: foodName ?? this.foodName,
      mealType: mealType ?? this.mealType,
      calories: calories ?? this.calories,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }
}

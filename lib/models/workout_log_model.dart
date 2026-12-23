import 'package:cloud_firestore/cloud_firestore.dart';

/// Workout activity log model matching the `workout_logs` Firestore collection.
class WorkoutLogModel {
  final String workoutId;
  final String uid;
  final String activityName;
  final int durationMin;
  final double caloriesBurned;
  final String date; // YYYY-MM-DD
  final DateTime createdAt;

  const WorkoutLogModel({
    required this.workoutId,
    required this.uid,
    required this.activityName,
    required this.durationMin,
    required this.caloriesBurned,
    required this.date,
    required this.createdAt,
  });

  factory WorkoutLogModel.fromMap(Map<String, dynamic> map) {
    return WorkoutLogModel(
      workoutId: map['workout_id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      activityName: map['activity_name'] as String? ?? '',
      durationMin: (map['duration_min'] as num?)?.toInt() ?? 0,
      caloriesBurned: (map['calories_burned'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] as String? ?? '',
      createdAt: (map['created_at'] is Timestamp)
          ? (map['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'workout_id': workoutId,
      'uid': uid,
      'activity_name': activityName,
      'duration_min': durationMin,
      'calories_burned': caloriesBurned,
      'date': date,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  WorkoutLogModel copyWith({
    String? activityName,
    int? durationMin,
    double? caloriesBurned,
    String? date,
  }) {
    return WorkoutLogModel(
      workoutId: workoutId,
      uid: uid,
      activityName: activityName ?? this.activityName,
      durationMin: durationMin ?? this.durationMin,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      date: date ?? this.date,
      createdAt: createdAt,
    );
  }
}

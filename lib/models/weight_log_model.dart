/// Weight & BMI progress log model matching the `weight_logs` Firestore collection.
class WeightLogModel {
  final String weightId;
  final String uid;
  final double weight; // kg
  final double bmi;
  final String date; // YYYY-MM-DD

  const WeightLogModel({
    required this.weightId,
    required this.uid,
    required this.weight,
    required this.bmi,
    required this.date,
  });

  factory WeightLogModel.fromMap(Map<String, dynamic> map) {
    return WeightLogModel(
      weightId: map['weight_id'] as String? ?? '',
      uid: map['uid'] as String? ?? '',
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      bmi: (map['bmi'] as num?)?.toDouble() ?? 0.0,
      date: map['date'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'weight_id': weightId,
      'uid': uid,
      'weight': weight,
      'bmi': bmi,
      'date': date,
    };
  }
}

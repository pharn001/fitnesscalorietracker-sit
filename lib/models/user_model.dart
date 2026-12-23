import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile model matching the `users` Firestore collection.
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String gender; // 'male' | 'female'
  final int age;
  final double weight; // kg
  final double height; // cm
  final double dailyCalorieGoal; // kcal
  final String village; // ບ້ານ
  final String district; // ເມືອງ
  final String province; // ແຂວງ
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.gender,
    required this.age,
    required this.weight,
    required this.height,
    required this.dailyCalorieGoal,
    this.village = '',
    this.district = '',
    this.province = '',
    required this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      gender: map['gender'] as String? ?? 'male',
      age: (map['age'] as num?)?.toInt() ?? 25,
      weight: (map['weight'] as num?)?.toDouble() ?? 65.0,
      height: (map['height'] as num?)?.toDouble() ?? 170.0,
      dailyCalorieGoal: (map['daily_calorie_goal'] as num?)?.toDouble() ?? 2000.0,
      village: map['village'] as String? ?? '',
      district: map['district'] as String? ?? '',
      province: map['province'] as String? ?? '',
      createdAt: (map['created_at'] is Timestamp)
          ? (map['created_at'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'gender': gender,
      'age': age,
      'weight': weight,
      'height': height,
      'daily_calorie_goal': dailyCalorieGoal,
      'village': village,
      'district': district,
      'province': province,
      'created_at': Timestamp.fromDate(createdAt),
    };
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? gender,
    int? age,
    double? weight,
    double? height,
    double? dailyCalorieGoal,
    String? village,
    String? district,
    String? province,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      village: village ?? this.village,
      district: district ?? this.district,
      province: province ?? this.province,
      createdAt: createdAt,
    );
  }
}

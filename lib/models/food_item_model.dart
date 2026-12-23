/// Catalog food item model matching the `foods` Firestore collection.
class FoodItemModel {
  final String id;
  final String name;
  final double calories;
  final String mealType; // 'breakfast', 'lunch', 'dinner', 'snack'
  final String category; // 'international', 'local'

  const FoodItemModel({
    required this.id,
    required this.name,
    required this.calories,
    required this.mealType,
    this.category = 'international',
  });

  factory FoodItemModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return FoodItemModel(
      id: (map['id'] as String?) ?? docId ?? '',
      name: map['name'] as String? ?? '',
      calories: (map['calories'] as num?)?.toDouble() ?? 0.0,
      mealType: map['meal_type'] as String? ?? 'lunch',
      category: map['category'] as String? ?? 'international',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'meal_type': mealType,
      'category': category,
    };
  }
}

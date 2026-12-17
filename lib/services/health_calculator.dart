/// Health & fitness calculation utilities (BMI, BMR, TDEE, MET calories).
class HealthCalculator {
  static const Map<String, double> activityMultipliers = {
    'Sedentary (little/no exercise)': 1.2,
    'Lightly Active (1-3 days/week)': 1.375,
    'Moderately Active (3-5 days/week)': 1.55,
    'Very Active (6-7 days/week)': 1.725,
    'Extra Active (athlete / physical job)': 1.9,
  };

  /// Preset activities with MET (Metabolic Equivalent of Task) values.
  static const Map<String, double> activityMets = {
    'Walking (Moderate)': 3.5,
    'Running (8 km/h)': 8.3,
    'Running (10 km/h)': 9.8,
    'Cycling (Moderate)': 6.8,
    'Swimming': 7.0,
    'Weightlifting': 5.0,
    'Yoga': 3.0,
    'HIIT Workout': 8.5,
    'Jump Rope': 11.0,
    'Badminton': 5.5,
    'Football / Soccer': 7.0,
  };

  /// Common preset foods for quick selection and search.
  static const List<Map<String, dynamic>> presetFoods = [
    {'name': 'Fried Rice (ເຂົ້າຜັດ)', 'calories': 450, 'meal': 'lunch'},
    {'name': 'Sticky Rice 150g (ເຂົ້າໜຽວ)', 'calories': 260, 'meal': 'lunch'},
    {'name': 'Papaya Salad (ຕຳໝາກຫຸ່ງ)', 'calories': 180, 'meal': 'lunch'},
    {'name': 'Grilled Chicken Breast (ປີ້ງອົກໄກ່)', 'calories': 240, 'meal': 'dinner'},
    {'name': 'Pho / Noodle Soup (ເຝີ)', 'calories': 380, 'meal': 'breakfast'},
    {'name': 'Boiled Eggs (2 eggs)', 'calories': 155, 'meal': 'breakfast'},
    {'name': 'Oatmeal with Milk', 'calories': 250, 'meal': 'breakfast'},
    {'name': 'Fresh Salad Bowl (ສະຫຼັດ)', 'calories': 160, 'meal': 'dinner'},
    {'name': 'Steamed Fish & Veggies', 'calories': 290, 'meal': 'dinner'},
    {'name': 'Banana (1 medium)', 'calories': 105, 'meal': 'snack'},
    {'name': 'Greek Yogurt', 'calories': 130, 'meal': 'snack'},
    {'name': 'Iced Americano (No Sugar)', 'calories': 15, 'meal': 'snack'},
    {'name': 'Iced Latte', 'calories': 180, 'meal': 'snack'},
  ];

  static double calculateBmi(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  static String bmiCategory(double bmi) {
    if (bmi <= 0) return 'N/A';
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  /// Mifflin-St Jeor BMR formula.
  static double calculateBmr({
    required String gender,
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    final base = (10 * weightKg) + (6.25 * heightCm) - (5 * age);
    return gender == 'female' ? base - 161 : base + 5;
  }

  static double calculateTdee(double bmr, double activityFactor) {
    return bmr * activityFactor;
  }

  static double calculateWorkoutCalories({
    required double met,
    required double weightKg,
    required int durationMin,
  }) {
    return met * weightKg * (durationMin / 60.0);
  }
}

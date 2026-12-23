/// Health & fitness calculation utilities (BMI, BMR, TDEE, MET calories).
class HealthCalculator {
  static const Map<String, double> activityMultipliers = {
    'ບໍ່ຄ່ອຍອອກກຳລັງກາຍ (ນັ່ງເຮັດວຽກ)': 1.2,
    'ອອກກຳລັງກາຍເບົາໆ (1-3 ມື້/ອາທິດ)': 1.375,
    'ອອກກຳລັງກາຍປານກາງ (3-5 ມື້/ອາທິດ)': 1.55,
    'ອອກກຳລັງກາຍໜັກ (6-7 ມື້/ອາທິດ)': 1.725,
    'ນັກກິລາ / ໃຊ້ແຮງງານໜັກທຸກມື້': 1.9,
  };

  /// Preset activities with MET (Metabolic Equivalent of Task) values.
  static const Map<String, double> activityMets = {
    'ຍ່າງ (ປານກາງ)': 3.5,
    'ແລ່ນ (8 km/h)': 8.3,
    'ແລ່ນ (10 km/h)': 9.8,
    'ຂີ່ລົດຖີບ': 6.8,
    'ລອຍນ້ຳ': 7.0,
    'ຍົກນ້ຳໜັກ': 5.0,
    'ໂຢຄະ': 3.0,
    'HIIT': 8.5,
    'ໂດດເຊືອກ': 11.0,
    'ຕີດອກປີກໄກ່': 5.5,
    'ເຕະບານ': 7.0,
  };

  /// Common preset foods for quick selection and search.
  static const List<Map<String, dynamic>> presetFoods = [
    {'name': 'ເຂົ້າຜັດ', 'calories': 450, 'meal': 'lunch'},
    {'name': 'ເຂົ້າໜຽວ (150g)', 'calories': 260, 'meal': 'lunch'},
    {'name': 'ຕຳໝາກຫຸ່ງ', 'calories': 180, 'meal': 'lunch'},
    {'name': 'ປີ້ງອົກໄກ່', 'calories': 240, 'meal': 'dinner'},
    {'name': 'ເຝີ', 'calories': 380, 'meal': 'breakfast'},
    {'name': 'ໄຂ່ຕົ້ມ (2 ໜ່ວຍ)', 'calories': 155, 'meal': 'breakfast'},
    {'name': 'ເຂົ້າໂອ໊ດໃສ່ນົມ', 'calories': 250, 'meal': 'breakfast'},
    {'name': 'ສະຫຼັດຜັກ', 'calories': 160, 'meal': 'dinner'},
    {'name': 'ປານຶ່ງ ແລະ ຜັກ', 'calories': 290, 'meal': 'dinner'},
    {'name': 'ໝາກກ້ວຍ (1 ໜ່ວຍ)', 'calories': 105, 'meal': 'snack'},
    {'name': 'ໂຢເກິດ', 'calories': 130, 'meal': 'snack'},
    {'name': 'ກາເຟດຳເຢັນ (ບໍ່ໃສ່ນ້ຳຕານ)', 'calories': 15, 'meal': 'snack'},
    {'name': 'ລາເຕ້ເຢັນ', 'calories': 180, 'meal': 'snack'},
  ];

  static double calculateBmi(double weightKg, double heightCm) {
    if (heightCm <= 0) return 0;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  static String bmiCategory(double bmi) {
    if (bmi <= 0) return 'N/A';
    if (bmi < 18.5) return 'ນ້ຳໜັກຕ່ຳກວ່າເກນ';
    if (bmi < 25.0) return 'ປົກກະຕິ';
    if (bmi < 30.0) return 'ນ້ຳໜັກເກີນ';
    return 'ຕຸ້ຍ';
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

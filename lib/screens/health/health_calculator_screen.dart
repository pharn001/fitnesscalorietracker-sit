import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';

class HealthCalculatorScreen extends StatefulWidget {
  const HealthCalculatorScreen({super.key});

  @override
  State<HealthCalculatorScreen> createState() => _HealthCalculatorScreenState();
}

class _HealthCalculatorScreenState extends State<HealthCalculatorScreen> {
  final _ageCtrl = TextEditingController(text: '25');
  final _weightCtrl = TextEditingController(text: '65');
  final _heightCtrl = TextEditingController(text: '170');
  String _gender = 'male';
  String _activityKey = HealthCalculator.activityMultipliers.keys.elementAt(1);
  int _goalOffset = 0; // -500 lose, 0 maintain, +300 gain
  bool _initialized = false;

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  void _syncFromUser(AuthProvider auth) {
    final user = auth.userProfile;
    if (user == null || _initialized) return;
    _ageCtrl.text = user.age.toString();
    _weightCtrl.text = user.weight.toString();
    _heightCtrl.text = user.height.toString();
    _gender = user.gender;
    _initialized = true;
  }

  Color _bmiColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25.0) return Colors.green;
    if (bmi < 30.0) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tracker = context.read<TrackerProvider>();
    _syncFromUser(auth);

    final age = int.tryParse(_ageCtrl.text) ?? 25;
    final weight = double.tryParse(_weightCtrl.text) ?? 65.0;
    final height = double.tryParse(_heightCtrl.text) ?? 170.0;
    final activityFactor =
        HealthCalculator.activityMultipliers[_activityKey] ?? 1.375;

    final bmi = HealthCalculator.calculateBmi(weight, height);
    final bmiCat = HealthCalculator.bmiCategory(bmi);
    final bmr = HealthCalculator.calculateBmr(
      gender: _gender,
      weightKg: weight,
      heightCm: height,
      age: age,
    );
    final tdee = HealthCalculator.calculateTdee(bmr, activityFactor);
    final recommendedGoal = (tdee + _goalOffset).clamp(1000.0, 6000.0);
    final primary = Theme.of(context).primaryColor;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Body Metrics',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'male', label: Text('Male')),
                      ButtonSegment(value: 'female', label: Text('Female')),
                    ],
                    selected: {_gender},
                    onSelectionChanged: (s) =>
                        setState(() => _gender = s.first),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Age (yrs)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _heightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Height (cm)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: _activityKey,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Activity Level',
                      border: OutlineInputBorder(),
                    ),
                    items: HealthCalculator.activityMultipliers.keys
                        .map(
                          (k) => DropdownMenuItem(value: k, child: Text(k)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _activityKey = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Calorie Goal Mode',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: -500, label: Text('Lose (-500)')),
                      ButtonSegment(value: 0, label: Text('Maintain')),
                      ButtonSegment(value: 300, label: Text('Gain (+300)')),
                    ],
                    selected: {_goalOffset},
                    onSelectionChanged: (s) =>
                        setState(() => _goalOffset = s.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  title: 'BMI',
                  value: bmi.toStringAsFixed(1),
                  subtitle: bmiCat,
                  color: _bmiColor(bmi),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  title: 'BMR',
                  value: bmr.round().toString(),
                  subtitle: 'kcal / day',
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  title: 'TDEE',
                  value: tdee.round().toString(),
                  subtitle: 'kcal / day',
                  color: Colors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            color: primary.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: primary.withValues(alpha: 0.3)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Recommended Daily Calorie Goal',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${recommendedGoal.round()} kcal / day',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: auth.userProfile == null
                ? null
                : () async {
                    final updated = auth.userProfile!.copyWith(
                      gender: _gender,
                      age: age,
                      weight: weight,
                      height: height,
                      dailyCalorieGoal: recommendedGoal.roundToDouble(),
                    );
                    await auth.updateProfile(updated);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Daily goal saved: ${recommendedGoal.round()} kcal',
                          ),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.check_circle_outline),
            label: const Text(
              'Save Goal to Profile',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              await tracker.addWeightLog(weight: weight, bmi: bmi);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logged weight ${weight.toStringAsFixed(1)} kg (BMI ${bmi.toStringAsFixed(1)})',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.monitor_weight_outlined),
            label: const Text(
              'Log Current Weight & BMI',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

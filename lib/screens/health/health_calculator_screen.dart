import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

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

  Color _bmiTextColor(double bmi, FreshEnergyTokens t) {
    if (bmi < 18.5) return t.waterText;
    if (bmi < 25.0) return t.accentText;
    if (bmi < 30.0) return t.accentSecondaryText;
    return t.overGoalText;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tracker = context.read<TrackerProvider>();
    final t = context.fresh;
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
    final numFmt = NumberFormat('#,##0');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FreshCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FreshSectionHeader(
                  title: 'ຂໍ້ມູນຮ່າງກາຍ',
                  subtitle: 'ປັບຄ່າເພື່ອຄິດໄລ່ BMI, BMR ແລະ TDEE ທັນທີ',
                ),
                const SizedBox(height: 16),
                FreshLabeledField(
                  label: 'ເພດ',
                  child: FreshSegmentedControl<String>(
                    options: const [
                      FreshSegmentOption(
                        value: 'male',
                        label: 'ຊາຍ',
                        icon: Icons.male_rounded,
                      ),
                      FreshSegmentOption(
                        value: 'female',
                        label: 'ຍິງ',
                        icon: Icons.female_rounded,
                      ),
                    ],
                    selected: _gender,
                    onChanged: (v) => setState(() => _gender = v),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FreshLabeledField(
                        label: 'ອາຍຸ (ປີ)',
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          style: t.numberStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(hintText: '25'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FreshLabeledField(
                        label: 'ນ້ຳໜັກ (kg)',
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: t.numberStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(hintText: '65'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FreshLabeledField(
                        label: 'ສ່ວນສູງ (cm)',
                        child: TextField(
                          controller: _heightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: t.numberStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: const InputDecoration(hintText: '170'),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FreshLabeledField(
                  label: 'ລະດັບການເຄື່ອນໄຫວ',
                  child: DropdownButtonFormField<String>(
                    initialValue: _activityKey,
                    isExpanded: true,
                    dropdownColor: t.surface,
                    iconEnabledColor: t.textSecondary,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: t.textPrimary,
                    ),
                    items: HealthCalculator.activityMultipliers.keys
                        .map(
                          (k) => DropdownMenuItem(
                            value: k,
                            child: Text(
                              k,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _activityKey = v);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                FreshLabeledField(
                  label: 'ເປົ້າໝາຍແຄລໍຣີ',
                  child: FreshSegmentedControl<int>(
                    options: const [
                      FreshSegmentOption(value: -500, label: 'ຫຼຸດ -500'),
                      FreshSegmentOption(value: 0, label: 'ຄົງທີ່'),
                      FreshSegmentOption(value: 300, label: 'ເພີ່ມ +300'),
                    ],
                    selected: _goalOffset,
                    onChanged: (v) => setState(() => _goalOffset = v),
                  ),
                ),
              ],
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
                  valueColor: _bmiTextColor(bmi, t),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  title: 'BMR',
                  value: numFmt.format(bmr.round()),
                  subtitle: 'kcal / ມື້',
                  valueColor: t.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  title: 'TDEE',
                  value: numFmt.format(tdee.round()),
                  subtitle: 'kcal / ມື້',
                  valueColor: t.accentText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FreshCard(
            backgroundColor: t.tint(t.accent, opacity: t.isDark ? 0.14 : 0.10),
            borderColor: t.accent.withValues(alpha: t.isDark ? 0.40 : 0.35),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              children: [
                Text(
                  'ເປົ້າໝາຍແຄລໍຣີຕໍ່ມື້ທີ່ແນະນຳ',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      numFmt.format(recommendedGoal.round()),
                      style: t.numberStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: t.accentText,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'kcal / ມື້',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: t.accentText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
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
                            'ບັນທຶກເປົ້າໝາຍແລ້ວ: ${numFmt.format(recommendedGoal.round())} kcal',
                          ),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
            label: const Text('ບັນທຶກເປົ້າໝາຍໃສ່ໂປຣໄຟລ໌'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await tracker.addWeightLog(weight: weight, bmi: bmi);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'ບັນທຶກນ້ຳໜັກ ${weight.toStringAsFixed(1)} kg (BMI ${bmi.toStringAsFixed(1)}) ແລ້ວ',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.monitor_weight_outlined, size: 20),
            label: const Text('ບັນທຶກນ້ຳໜັກ & BMI ປັດຈຸບັນ'),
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
  final Color valueColor;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return FreshCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: t.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: t.numberStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: valueColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: t.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

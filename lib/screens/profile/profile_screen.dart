import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  final _villageCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  String _gender = 'male';
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _goalCtrl.dispose();
    _villageCtrl.dispose();
    _districtCtrl.dispose();
    _provinceCtrl.dispose();
    super.dispose();
  }

  void _syncFields(AuthProvider auth) {
    final user = auth.userProfile;
    if (user == null || _initialized) return;
    _nameCtrl.text = user.name;
    _ageCtrl.text = user.age.toString();
    _weightCtrl.text = user.weight.toString();
    _heightCtrl.text = user.height.toString();
    _goalCtrl.text = user.dailyCalorieGoal.round().toString();
    _villageCtrl.text = user.village;
    _districtCtrl.text = user.district;
    _provinceCtrl.text = user.province;
    _gender = user.gender;
    _initialized = true;
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final tracker = context.read<TrackerProvider>();
    final user = auth.userProfile;
    if (user == null) return;

    final newWeight = double.parse(_weightCtrl.text);
    final newHeight = double.parse(_heightCtrl.text);
    final weightChanged = (newWeight - user.weight).abs() >= 0.01;

    final updated = user.copyWith(
      name: _nameCtrl.text.trim(),
      gender: _gender,
      age: int.parse(_ageCtrl.text),
      weight: newWeight,
      height: newHeight,
      dailyCalorieGoal: double.parse(_goalCtrl.text),
      village: _villageCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      province: _provinceCtrl.text.trim(),
    );

    await auth.updateProfile(updated);

    if (weightChanged) {
      final bmi = HealthCalculator.calculateBmi(newWeight, newHeight);
      await tracker.addWeightLog(weight: newWeight, bmi: bmi);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ອັບເດດຂໍ້ມູນສ່ວນຕົວສຳເລັດ')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final user = auth.userProfile;
    final t = context.fresh;
    _syncFields(auth);

    if (user == null) {
      return Center(child: CircularProgressIndicator(color: t.accent));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FreshCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: t.tint(t.accent),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_rounded,
                      size: 30,
                      color: t.accentText,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: t.textSecondary,
                          ),
                        ),
                        if (user.village.isNotEmpty ||
                            user.district.isNotEmpty ||
                            user.province.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            [
                              if (user.village.isNotEmpty) 'ບ້ານ ${user.village}',
                              if (user.district.isNotEmpty) 'ເມືອງ ${user.district}',
                              if (user.province.isNotEmpty) 'ແຂວງ ${user.province}',
                            ].join(', '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Tooltip(
                    message: 'ປ່ຽນຮູບແບບສີ',
                    child: InkWell(
                      onTap: themeProvider.toggleTheme,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: t.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.border),
                        ),
                        child: Icon(
                          themeProvider.isDarkMode
                              ? Icons.light_mode_rounded
                              : Icons.dark_mode_rounded,
                          size: 20,
                          color: themeProvider.isDarkMode
                              ? t.accentSecondary
                              : t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FreshCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FreshSectionHeader(
                    title: 'ຂໍ້ມູນສ່ວນຕົວ',
                    subtitle: 'ແກ້ໄຂຂໍ້ມູນພື້ນຖານ ແລະ ເປົ້າໝາຍປະຈຳວັນ',
                  ),
                  const SizedBox(height: 16),
                  FreshLabeledField(
                    label: 'ຊື່ ແລະ ນາມສະກຸນ',
                    child: TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        hintText: 'ປ້ອນຊື່ ແລະ ນາມສະກຸນ',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'ກະລຸນາປ້ອນຊື່'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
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
                          child: TextFormField(
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                            style: t.numberStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            validator: (v) => int.tryParse(v ?? '') == null
                                ? 'ບໍ່ຖືກ'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FreshLabeledField(
                          label: 'ນ້ຳໜັກ (kg)',
                          child: TextFormField(
                            controller: _weightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: t.numberStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            validator: (v) => double.tryParse(v ?? '') == null
                                ? 'ບໍ່ຖືກ'
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FreshLabeledField(
                          label: 'ສ່ວນສູງ (cm)',
                          child: TextFormField(
                            controller: _heightCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: t.numberStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            validator: (v) => double.tryParse(v ?? '') == null
                                ? 'ບໍ່ຖືກ'
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FreshLabeledField(
                    label: 'ເປົ້າໝາຍແຄລໍຣີຕໍ່ມື້ (kcal)',
                    child: TextFormField(
                      controller: _goalCtrl,
                      keyboardType: TextInputType.number,
                      style: t.numberStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: const InputDecoration(
                        suffixText: 'kcal',
                      ),
                      validator: (v) => double.tryParse(v ?? '') == null
                          ? 'ກະລຸນາປ້ອນຕົວເລກໃຫ້ຖືກຕ້ອງ'
                          : null,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FreshLabeledField(
                    label: 'ບ້ານ',
                    child: TextFormField(
                      controller: _villageCtrl,
                      decoration: const InputDecoration(
                        hintText: 'ປ້ອນຊື່ບ້ານ',
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: FreshLabeledField(
                          label: 'ເມືອງ',
                          child: TextFormField(
                            controller: _districtCtrl,
                            decoration: const InputDecoration(
                              hintText: 'ປ້ອນເມືອງ',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FreshLabeledField(
                          label: 'ແຂວງ',
                          child: TextFormField(
                            controller: _provinceCtrl,
                            decoration: const InputDecoration(
                              hintText: 'ປ້ອນແຂວງ',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: auth.isLoading ? null : _saveProfile,
                    icon: const Icon(Icons.save_rounded, size: 20),
                    label: const Text('ບັນທຶກຂໍ້ມູນ'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: t.overGoalText,
                side: BorderSide(color: t.overGoal, width: 1.3),
              ),
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text('ອອກຈາກລະບົບ'),
            ),
          ],
        ),
      ),
    );
  }
}

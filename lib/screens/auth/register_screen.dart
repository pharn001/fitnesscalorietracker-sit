import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '25');
  final _weightCtrl = TextEditingController(text: '65');
  final _heightCtrl = TextEditingController(text: '170');
  final _villageCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _provinceCtrl = TextEditingController();
  String _gender = 'male';
  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _villageCtrl.dispose();
    _districtCtrl.dispose();
    _provinceCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.register(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      gender: _gender,
      age: int.parse(_ageCtrl.text),
      weight: double.parse(_weightCtrl.text),
      height: double.parse(_heightCtrl.text),
      village: _villageCtrl.text,
      district: _districtCtrl.text,
      province: _provinceCtrl.text,
    );
    if (ok && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final t = context.fresh;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ສ້າງບັນຊີໃໝ່'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        child: Form(
          key: _formKey,
          child: FreshCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (auth.errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: t.tint(t.overGoal),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: t.overGoal.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      auth.errorMessage!,
                      style: TextStyle(
                        color: t.overGoalText,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                FreshLabeledField(
                  label: 'ຊື່ ແລະ ນາມສະກຸນ',
                  child: TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'ປ້ອນຊື່ ແລະ ນາມສະກຸນ',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນຊື່'
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                FreshLabeledField(
                  label: 'ອີເມວ',
                  child: TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'example@email.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'ກະລຸນາປ້ອນອີເມວ';
                      }
                      if (!v.contains('@')) return 'ກະລຸນາປ້ອນອີເມວໃຫ້ຖືກຕ້ອງ';
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 14),
                FreshLabeledField(
                  label: 'ລະຫັດຜ່ານ',
                  child: TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'ຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'ຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ'
                        : null,
                  ),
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
                        child: TextFormField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          style: t.numberStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            if (n == null || n <= 0 || n > 120) return 'ບໍ່ຖືກ';
                            return null;
                          },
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
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n <= 0) return 'ບໍ່ຖືກ';
                            return null;
                          },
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
                          validator: (v) {
                            final n = double.tryParse(v ?? '');
                            if (n == null || n <= 0) return 'ບໍ່ຖືກ';
                            return null;
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FreshLabeledField(
                  label: 'ບ້ານ',
                  child: TextFormField(
                    controller: _villageCtrl,
                    decoration: const InputDecoration(
                      hintText: 'ປ້ອນຊື່ບ້ານ',
                      prefixIcon: Icon(Icons.home_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນບ້ານ'
                        : null,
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
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'ກະລຸນາປ້ອນເມືອງ'
                              : null,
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
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'ກະລຸນາປ້ອນແຂວງ'
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: auth.isLoading ? null : _submit,
                    child: auth.isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: t.onAccentButton,
                            ),
                          )
                        : const Text('ສະໝັກສະມາຊິກ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/workout_log_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  void _shiftDate(TrackerProvider tracker, int days) {
    final current = DateTime.parse(tracker.selectedDate);
    tracker.setSelectedDate(current.add(Duration(days: days)));
  }

  Future<void> _pickDate(TrackerProvider tracker) async {
    final current = DateTime.parse(tracker.selectedDate);
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) tracker.setSelectedDate(picked);
  }

  Future<void> _showWorkoutDialog({WorkoutLogModel? existing}) async {
    final userWeight =
        context.read<AuthProvider>().userProfile?.weight ?? 65.0;
    await showDialog<void>(
      context: context,
      builder: (_) => _WorkoutFormDialog(
        existing: existing,
        userWeight: userWeight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<TrackerProvider>();
    final t = context.fresh;
    final numFmt = NumberFormat('#,##0');

    final logs = tracker.workoutLogsForSelectedDate;
    final totalBurned = tracker.totalWorkoutCaloriesForSelectedDate;
    final totalMins = logs.fold<int>(0, (sum, w) => sum + w.durationMin);
    final formattedDate = DateFormat('EEE, dd MMM yyyy')
        .format(DateTime.parse(tracker.selectedDate));

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: FreshDateBar(
              formattedDate: formattedDate,
              onPrevious: () => _shiftDate(tracker, -1),
              onPickDate: () => _pickDate(tracker),
              onNext: () => _shiftDate(tracker, 1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: FreshCard(
              backgroundColor:
                  t.tint(t.accentSecondary, opacity: t.isDark ? 0.14 : 0.11),
              borderColor:
                  t.accentSecondary.withValues(alpha: t.isDark ? 0.40 : 0.35),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: t.tint(
                        t.accentSecondary,
                        opacity: t.isDark ? 0.24 : 0.18,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.local_fire_department_rounded,
                      color: t.accentSecondaryText,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ເຜົາຜານລວມມື້ນີ້',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${logs.length} ກິດຈະກຳ • $totalMins ນາທີ',
                          style: TextStyle(
                            fontSize: 12,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        numFmt.format(totalBurned.round()),
                        style: t.numberStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: t.accentSecondaryText,
                        ),
                      ),
                      Text(
                        'kcal',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: t.accentSecondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: logs.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                    child: Center(
                      child: FreshEmptyState(
                        icon: Icons.directions_run_rounded,
                        title: 'ຍັງບໍ່ມີບັນທຶກການອອກກຳລັງກາຍ',
                        subtitle:
                            'ເລີ່ມເຄື່ອນໄຫວຮ່າງກາຍມື້ນີ້! ບັນທຶກກິດຈະກຳເພື່ອຄຳນວນແຄລໍຣີທີ່ເຜົາຜານ',
                        actionLabel: 'ເພີ່ມກິດຈະກຳ',
                        onAction: () => _showWorkoutDialog(),
                        accentColor: t.accentSecondary,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
                    itemCount: logs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final item = logs[i];
                      return FreshCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: t.tint(t.accentSecondary),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.directions_run_rounded,
                                color: t.accentSecondaryText,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.activityName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.durationMin} ນາທີ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  numFmt.format(item.caloriesBurned.round()),
                                  style: t.numberStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: t.accentSecondaryText,
                                  ),
                                ),
                                Text(
                                  'kcal',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'ແກ້ໄຂ',
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 19,
                                color: t.textSecondary,
                              ),
                              onPressed: () =>
                                  _showWorkoutDialog(existing: item),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'ລຶບ',
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: t.overGoalText,
                              ),
                              onPressed: () =>
                                  tracker.deleteWorkout(item.workoutId),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: t.accentSecondary,
        foregroundColor: t.isDark ? t.background : t.textPrimary,
        onPressed: () => _showWorkoutDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'ເພີ່ມກິດຈະກຳ',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _WorkoutFormDialog extends StatefulWidget {
  final WorkoutLogModel? existing;
  final double userWeight;

  const _WorkoutFormDialog({
    required this.existing,
    required this.userWeight,
  });

  @override
  State<_WorkoutFormDialog> createState() => _WorkoutFormDialogState();
}

class _WorkoutFormDialogState extends State<_WorkoutFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _activityCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _calCtrl;
  late double _selectedMet;

  @override
  void initState() {
    super.initState();
    final defaultActivity = HealthCalculator.activityMets.keys.elementAt(1);
    final existing = widget.existing;
    _activityCtrl =
        TextEditingController(text: existing?.activityName ?? defaultActivity);
    _durationCtrl = TextEditingController(
      text: existing != null ? existing.durationMin.toString() : '30',
    );
    _selectedMet = HealthCalculator.activityMets[_activityCtrl.text] ??
        HealthCalculator.activityMets[defaultActivity]!;
    _calCtrl = TextEditingController(
      text: existing != null
          ? existing.caloriesBurned.round().toString()
          : HealthCalculator.calculateWorkoutCalories(
              met: _selectedMet,
              weightKg: widget.userWeight,
              durationMin: 30,
            ).round().toString(),
    );
  }

  void _recalculate() {
    final mins = int.tryParse(_durationCtrl.text) ?? 0;
    final burned = HealthCalculator.calculateWorkoutCalories(
      met: _selectedMet,
      weightKg: widget.userWeight,
      durationMin: mins,
    );
    setState(() {
      _calCtrl.text = burned.round().toString();
    });
  }

  @override
  void dispose() {
    _activityCtrl.dispose();
    _durationCtrl.dispose();
    _calCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final existing = widget.existing;
    return AlertDialog(
      title: Text(
        existing == null ? 'ບັນທຶກການອອກກຳລັງກາຍ' : 'ແກ້ໄຂການອອກກຳລັງກາຍ',
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FreshLabeledField(
                  label: 'ເລືອກກິດຈະກຳ (ຄຳນວນ kcal ອັດຕະໂນມັດ)',
                  child: DropdownButtonFormField<String>(
                    initialValue: HealthCalculator.activityMets
                            .containsKey(_activityCtrl.text)
                        ? _activityCtrl.text
                        : null,
                    isExpanded: true,
                    dropdownColor: t.surface,
                    hint: const Text('ເລືອກກິດຈະກຳ'),
                    items: HealthCalculator.activityMets.keys
                        .map(
                          (k) => DropdownMenuItem(
                            value: k,
                            child: Text(k),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      _activityCtrl.text = v;
                      _selectedMet = HealthCalculator.activityMets[v]!;
                      _recalculate();
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ຊື່ກິດຈະກຳ',
                  child: TextFormField(
                    controller: _activityCtrl,
                    decoration: const InputDecoration(
                      hintText: 'ເຊັ່ນ: ແລ່ນ, ລອຍນ້ຳ',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນຊື່ກິດຈະກຳ'
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ໄລຍະເວລາ (ນາທີ)',
                  child: TextFormField(
                    controller: _durationCtrl,
                    keyboardType: TextInputType.number,
                    style: t.numberStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      suffixText: 'ນາທີ',
                    ),
                    onChanged: (_) => _recalculate(),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) {
                        return 'ກະລຸນາປ້ອນຈຳນວນນາທີ';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ແຄລໍຣີທີ່ເຜົາຜານ (kcal)',
                  child: TextFormField(
                    controller: _calCtrl,
                    keyboardType: TextInputType.number,
                    style: t.numberStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      suffixText: 'kcal',
                    ),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) {
                        return 'ກະລຸນາປ້ອນແຄລໍຣີ';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('ຍົກເລີກ'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (!_formKey.currentState!.validate()) return;
            final tracker = context.read<TrackerProvider>();
            if (existing == null) {
              await tracker.addWorkout(
                activityName: _activityCtrl.text.trim(),
                durationMin: int.parse(_durationCtrl.text),
                caloriesBurned: double.parse(_calCtrl.text),
              );
            } else {
              await tracker.updateWorkout(
                existing.copyWith(
                  activityName: _activityCtrl.text.trim(),
                  durationMin: int.parse(_durationCtrl.text),
                  caloriesBurned: double.parse(_calCtrl.text),
                ),
              );
            }
            if (context.mounted) Navigator.pop(context);
          },
          child: Text(existing == null ? 'ເພີ່ມ' : 'ບັນທຶກ'),
        ),
      ],
    );
  }
}

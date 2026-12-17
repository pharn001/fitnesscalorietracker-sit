import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/workout_log_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';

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
    final activityCtrl =
        TextEditingController(text: existing?.activityName ?? 'Running (8 km/h)');
    final durationCtrl = TextEditingController(
      text: existing != null ? existing.durationMin.toString() : '30',
    );
    final calCtrl = TextEditingController(
      text: existing != null
          ? existing.caloriesBurned.round().toString()
          : HealthCalculator.calculateWorkoutCalories(
              met: HealthCalculator.activityMets['Running (8 km/h)']!,
              weightKg: userWeight,
              durationMin: 30,
            ).round().toString(),
    );
    double selectedMet = HealthCalculator.activityMets['Running (8 km/h)']!;
    final formKey = GlobalKey<FormState>();

    void recalculate(StateSetter setDialogState) {
      final mins = int.tryParse(durationCtrl.text) ?? 0;
      final burned = HealthCalculator.calculateWorkoutCalories(
        met: selectedMet,
        weightKg: userWeight,
        durationMin: mins,
      );
      setDialogState(() {
        calCtrl.text = burned.round().toString();
      });
    }

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Log Workout' : 'Edit Workout'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Preset Activity (Auto-calculates kcal)',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: HealthCalculator.activityMets
                            .containsKey(activityCtrl.text)
                        ? activityCtrl.text
                        : null,
                    isExpanded: true,
                    hint: const Text('Select preset activity'),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: HealthCalculator.activityMets.keys
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      activityCtrl.text = v;
                      selectedMet = HealthCalculator.activityMets[v]!;
                      recalculate(setDialogState);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: activityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Activity Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: durationCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Duration (minutes)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => recalculate(setDialogState),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Enter valid minutes';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Calories Burned (kcal)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) return 'Enter valid calories';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final tracker = context.read<TrackerProvider>();
                if (existing == null) {
                  await tracker.addWorkout(
                    activityName: activityCtrl.text.trim(),
                    durationMin: int.parse(durationCtrl.text),
                    caloriesBurned: double.parse(calCtrl.text),
                  );
                } else {
                  await tracker.updateWorkout(
                    existing.copyWith(
                      activityName: activityCtrl.text.trim(),
                      durationMin: int.parse(durationCtrl.text),
                      caloriesBurned: double.parse(calCtrl.text),
                    ),
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<TrackerProvider>();
    final primary = Theme.of(context).primaryColor;
    final logs = tracker.workoutLogsForSelectedDate;
    final formattedDate = DateFormat('EEE, dd MMM yyyy')
        .format(DateTime.parse(tracker.selectedDate));

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: primary.withValues(alpha: 0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shiftDate(tracker, -1),
                ),
                InkWell(
                  onTap: () => _pickDate(tracker),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, size: 16, color: primary),
                      const SizedBox(width: 8),
                      Text(
                        formattedDate,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shiftDate(tracker, 1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              color: Colors.orange.withValues(alpha: 0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_fire_department, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'Total Burned Today',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(
                      '${tracker.totalWorkoutCaloriesForSelectedDate.round()} kcal',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: logs.isEmpty
                ? const Center(
                    child: Text(
                      'No workouts logged for this date.\nTap + to log an activity.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                    itemCount: logs.length,
                    itemBuilder: (_, i) {
                      final item = logs[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.orange.withValues(alpha: 0.15),
                            child: const Icon(
                              Icons.directions_run,
                              color: Colors.orange,
                            ),
                          ),
                          title: Text(
                            item.activityName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${item.durationMin} min • ${item.caloriesBurned.round()} kcal burned',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () =>
                                    _showWorkoutDialog(existing: item),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    tracker.deleteWorkout(item.workoutId),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        onPressed: () => _showWorkoutDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Workout'),
      ),
    );
  }
}

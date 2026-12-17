import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/food_log_model.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  String _searchQuery = '';
  String _selectedMealFilter = 'all';

  static const _mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];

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

  Future<void> _showFoodDialog({FoodLogModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.foodName ?? '');
    final calCtrl = TextEditingController(
      text: existing != null ? existing.calories.round().toString() : '',
    );
    String mealType = existing?.mealType ?? 'breakfast';
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Food Log' : 'Edit Food Log'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (existing == null) ...[
                    const Text(
                      'Quick Pick Preset',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: HealthCalculator.presetFoods.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemBuilder: (_, i) {
                          final item = HealthCalculator.presetFoods[i];
                          return ActionChip(
                            label: Text(
                              '${item['name']} (${item['calories']})',
                              style: const TextStyle(fontSize: 12),
                            ),
                            onPressed: () {
                              setDialogState(() {
                                nameCtrl.text = item['name'] as String;
                                calCtrl.text =
                                    (item['calories'] as num).toString();
                                mealType = item['meal'] as String;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Food Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: mealType,
                    decoration: const InputDecoration(
                      labelText: 'Meal Type',
                      border: OutlineInputBorder(),
                    ),
                    items: _mealTypes
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m[0].toUpperCase() + m.substring(1)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => mealType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: calCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Calories (kcal)',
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
                  await tracker.addFood(
                    foodName: nameCtrl.text.trim(),
                    mealType: mealType,
                    calories: double.parse(calCtrl.text),
                  );
                } else {
                  await tracker.updateFood(
                    existing.copyWith(
                      foodName: nameCtrl.text.trim(),
                      mealType: mealType,
                      calories: double.parse(calCtrl.text),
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

  IconData _mealIcon(String meal) {
    switch (meal) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      default:
        return Icons.cookie_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<TrackerProvider>();
    final primary = Theme.of(context).primaryColor;
    final logs = tracker.foodLogsForSelectedDate.where((item) {
      final matchesMeal =
          _selectedMealFilter == 'all' || item.mealType == _selectedMealFilter;
      final matchesQuery = _searchQuery.isEmpty ||
          item.foodName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesMeal && matchesQuery;
    }).toList();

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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search food logs...',
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${tracker.totalFoodCaloriesForSelectedDate.round()} kcal',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: ['all', ..._mealTypes].map((meal) {
                final selected = _selectedMealFilter == meal;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(meal[0].toUpperCase() + meal.substring(1)),
                    selected: selected,
                    onSelected: (_) =>
                        setState(() => _selectedMealFilter = meal),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: logs.isEmpty
                ? const Center(
                    child: Text(
                      'No food logs for this date.\nTap + to add a meal.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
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
                            backgroundColor: primary.withValues(alpha: 0.12),
                            child: Icon(_mealIcon(item.mealType), color: primary),
                          ),
                          title: Text(
                            item.foodName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${item.mealType[0].toUpperCase()}${item.mealType.substring(1)} • ${item.calories.round()} kcal',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () =>
                                    _showFoodDialog(existing: item),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    tracker.deleteFood(item.logId),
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
        backgroundColor: primary,
        foregroundColor: Colors.white,
        onPressed: () => _showFoodDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Food'),
      ),
    );
  }
}

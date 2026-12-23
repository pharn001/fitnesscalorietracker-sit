import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/food_item_model.dart';
import '../../models/food_log_model.dart';
import '../../providers/tracker_provider.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});

  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  String _searchQuery = '';
  String _selectedMealFilter = 'all';

  static const _mealTypes = ['breakfast', 'lunch', 'dinner', 'snack'];

  String _mealLabel(String meal) {
    switch (meal) {
      case 'all':
        return 'ທັງໝົດ';
      case 'breakfast':
        return 'ອາຫານເຊົ້າ';
      case 'lunch':
        return 'ອາຫານທ່ຽງ';
      case 'dinner':
        return 'ອາຫານແລງ';
      case 'snack':
        return 'ອາຫານວ່າງ';
      default:
        return meal;
    }
  }

  IconData _mealIcon(String meal) {
    switch (meal) {
      case 'breakfast':
        return Icons.wb_twilight_rounded;
      case 'lunch':
        return Icons.lunch_dining_rounded;
      case 'dinner':
        return Icons.dinner_dining_rounded;
      default:
        return Icons.cookie_outlined;
    }
  }

  Color _mealColor(String meal, FreshEnergyTokens t) {
    switch (meal) {
      case 'breakfast':
        return t.accentSecondary;
      case 'lunch':
        return t.accent;
      case 'dinner':
        return t.overGoal;
      default:
        return t.water;
    }
  }

  Color _mealTextColor(String meal, FreshEnergyTokens t) {
    switch (meal) {
      case 'breakfast':
        return t.accentSecondaryText;
      case 'lunch':
        return t.accentText;
      case 'dinner':
        return t.overGoalText;
      default:
        return t.waterText;
    }
  }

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
    await showDialog<void>(
      context: context,
      builder: (_) => _FoodFormDialog(
        existing: existing,
        initialMealType: existing?.mealType ??
            (_selectedMealFilter == 'all' ? 'breakfast' : _selectedMealFilter),
        mealTypes: _mealTypes,
        mealLabel: _mealLabel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tracker = context.watch<TrackerProvider>();
    final t = context.fresh;
    final numFmt = NumberFormat('#,##0');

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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'ຄົ້ນຫາລາຍການອາຫານ...',
                      prefixIcon: Icon(Icons.search_rounded),
                      isDense: true,
                    ),
                    onChanged: (v) => setState(() => _searchQuery = v),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: t.tint(t.accent),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: t.accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    '${numFmt.format(tracker.totalFoodCaloriesForSelectedDate.round())} kcal',
                    style: t.numberStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: t.accentText,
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
                    showCheckmark: false,
                    label: Text(
                      _mealLabel(meal),
                      style: TextStyle(
                        color: selected ? t.onAccentButton : t.textPrimary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                    selected: selected,
                    selectedColor: t.accentButton,
                    backgroundColor: t.surface,
                    side: BorderSide(
                      color: selected ? t.accentButton : t.border,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedMealFilter = meal),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: logs.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 90),
                    child: Center(
                      child: FreshEmptyState(
                        icon: Icons.restaurant_menu_rounded,
                        title: _searchQuery.isNotEmpty
                            ? 'ບໍ່ພົບລາຍການອາຫານທີ່ຄົ້ນຫາ'
                            : 'ຍັງບໍ່ມີລາຍການອາຫານໃນມື້ນີ້',
                        subtitle: _searchQuery.isNotEmpty
                            ? 'ລອງປ່ຽນຄຳຄົ້ນຫາ ຫຼື ເລືອກຄາບອາຫານອື່ນ'
                            : 'ບັນທຶກມື້ອາຫານເພື່ອຕິດຕາມແຄລໍຣີປະຈຳວັນຂອງທ່ານ',
                        actionLabel: 'ເພີ່ມອາຫານ',
                        onAction: () => _showFoodDialog(),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                    itemCount: logs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final item = logs[i];
                      final mealCol = _mealColor(item.mealType, t);
                      final mealTextCol = _mealTextColor(item.mealType, t);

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
                                color: t.tint(mealCol),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _mealIcon(item.mealType),
                                color: mealTextCol,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.foodName,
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
                                    _mealLabel(item.mealType),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: mealTextCol,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  numFmt.format(item.calories.round()),
                                  style: t.numberStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: t.textPrimary,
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
                              onPressed: () => _showFoodDialog(existing: item),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'ລຶບ',
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: t.overGoalText,
                              ),
                              onPressed: () => tracker.deleteFood(item.logId),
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
        onPressed: () => _showFoodDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('ເພີ່ມອາຫານ'),
      ),
    );
  }
}

class _FoodFormDialog extends StatefulWidget {
  final FoodLogModel? existing;
  final String initialMealType;
  final List<String> mealTypes;
  final String Function(String) mealLabel;

  const _FoodFormDialog({
    required this.existing,
    required this.initialMealType,
    required this.mealTypes,
    required this.mealLabel,
  });

  @override
  State<_FoodFormDialog> createState() => _FoodFormDialogState();
}

class _FoodFormDialogState extends State<_FoodFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _calCtrl;
  late String _mealType;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.foodName ?? '');
    _calCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.calories.round().toString()
          : '',
    );
    _mealType = widget.initialMealType;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    super.dispose();
  }

  void _selectFoodItem(FoodItemModel item) {
    setState(() {
      _nameCtrl.text = item.name;
      _nameCtrl.selection = TextSelection.collapsed(offset: item.name.length);
      _calCtrl.text = item.calories.round().toString();
      _mealType = item.mealType;
      _showSuggestions = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final catalog = context.watch<TrackerProvider>().foodCatalog;
    final existing = widget.existing;
    final query = _nameCtrl.text.trim().toLowerCase();
    final suggestions = (_showSuggestions && query.isNotEmpty)
        ? catalog
            .where((item) => item.name.toLowerCase().contains(query))
            .toList()
        : const <FoodItemModel>[];

    return AlertDialog(
      title: Text(
        existing == null ? 'ເພີ່ມລາຍການອາຫານ' : 'ແກ້ໄຂລາຍການອາຫານ',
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
                if (existing == null) ...[
                  Text(
                    'ເລືອກອາຫານດ່ວນ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: catalog.take(15).map((item) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ActionChip(
                              label: Text(
                                '${item.name} (${item.calories.round()})',
                              ),
                              onPressed: () => _selectFoodItem(item),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                FreshLabeledField(
                  label: 'ຊື່ອາຫານ',
                  child: TextFormField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      hintText: 'ພິມຊື່ອາຫານ ເຊັ່ນ: Pizza, ສະເຕັກ, ເຂົ້າຜັດ',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _nameCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                setState(() {
                                  _nameCtrl.clear();
                                  _showSuggestions = false;
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() => _showSuggestions = true),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນຊື່ອາຫານ'
                        : null,
                  ),
                ),
                if (suggestions.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 170),
                    decoration: BoxDecoration(
                      color: t.surfaceSubtle,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.border),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: suggestions.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: t.border),
                      itemBuilder: (_, index) {
                        final item = suggestions[index];
                        return ListTile(
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          title: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: t.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            widget.mealLabel(item.mealType),
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary,
                            ),
                          ),
                          trailing: Text(
                            '${item.calories.round()} kcal',
                            style: t.numberStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: t.accentText,
                            ),
                          ),
                          onTap: () => _selectFoodItem(item),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ຄາບອາຫານ',
                  child: DropdownButtonFormField<String>(
                    initialValue: _mealType,
                    dropdownColor: t.surface,
                    items: widget.mealTypes
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(widget.mealLabel(m)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _mealType = v);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ແຄລໍຣີ (kcal)',
                  child: TextFormField(
                    controller: _calCtrl,
                    keyboardType: TextInputType.number,
                    style: t.numberStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0',
                      suffixText: 'kcal',
                    ),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      if (n == null || n <= 0) {
                        return 'ກະລຸນາປ້ອນແຄລໍຣີໃຫ້ຖືກຕ້ອງ';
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
              await tracker.addFood(
                foodName: _nameCtrl.text.trim(),
                mealType: _mealType,
                calories: double.parse(_calCtrl.text),
              );
            } else {
              await tracker.updateFood(
                existing.copyWith(
                  foodName: _nameCtrl.text.trim(),
                  mealType: _mealType,
                  calories: double.parse(_calCtrl.text),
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

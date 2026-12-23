import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tracker_provider.dart';
import '../../services/health_calculator.dart';
import '../../theme/fresh_energy_theme.dart';
import '../../widgets/fresh_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const int _waterGoalGlasses = 8; // 8 x 250ml = 2,000 ml
  static const int _mlPerGlass = 250;

  int _waterGlasses = 0;
  String? _loadedWaterKey;

  String _waterPrefKey(String uid, String date) => 'water_glasses_${uid}_$date';

  Future<void> _ensureWaterLoaded(String uid, String date) async {
    final key = _waterPrefKey(uid, date);
    if (_loadedWaterKey == key) return;
    _loadedWaterKey = key;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getInt(key) ?? 0;
    if (mounted && _loadedWaterKey == key) {
      setState(() => _waterGlasses = saved);
    }
  }

  Future<void> _setWaterGlasses(String uid, String date, int value) async {
    final clamped = value.clamp(0, 16);
    setState(() => _waterGlasses = clamped);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_waterPrefKey(uid, date), clamped);
  }

  String _mealLabel(String meal) {
    switch (meal) {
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

  Future<void> _showQuickAddFoodDialog(String initialMealType) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _QuickAddFoodDialog(
        initialMealType: initialMealType,
        mealLabel: _mealLabel,
      ),
    );
  }

  Future<void> _showQuickWeightDialog() async {
    final user = context.read<AuthProvider>().userProfile;
    await showDialog<void>(
      context: context,
      builder: (_) => _QuickWeightDialog(initialWeight: user?.weight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tracker = context.watch<TrackerProvider>();
    final user = auth.userProfile;
    final t = context.fresh;

    final uid = auth.firebaseUser?.uid ?? 'guest';
    _ensureWaterLoaded(uid, tracker.selectedDate);

    final goal = user?.dailyCalorieGoal ?? 2000.0;
    final intake = tracker.totalFoodCaloriesForSelectedDate;
    final burned = tracker.totalWorkoutCaloriesForSelectedDate;
    final net = tracker.netCaloriesForSelectedDate;
    final remaining = goal - net;
    final isOverGoal = net > goal;
    final ringProgress = goal > 0 ? (net / goal).clamp(0.0, 1.0) : 0.0;

    // Estimated balanced daily macros derived strictly from calorie totals (30% P / 45% C / 25% F)
    final proteinGoalG = (goal * 0.30) / 4.0;
    final carbsGoalG = (goal * 0.45) / 4.0;
    final fatGoalG = (goal * 0.25) / 9.0;

    final proteinCurrentG = (intake * 0.30) / 4.0;
    final carbsCurrentG = (intake * 0.45) / 4.0;
    final fatCurrentG = (intake * 0.25) / 9.0;

    final selectedDateObj = DateTime.parse(tracker.selectedDate);
    final isToday = tracker.selectedDate ==
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    final formattedDate = DateFormat('EEE, dd MMM yyyy').format(selectedDateObj);

    final sevenDays = tracker.last7DaysSummary;
    final hasAny7DayData =
        sevenDays.any((d) => d.intake > 0 || d.burned > 0);
    final weightLogs = tracker.weightLogs;
    final mealBreakdown = tracker.mealBreakdownForSelectedDate;
    final dayFoodLogs = tracker.foodLogsForSelectedDate;
    final numberFmt = NumberFormat('#,##0');

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final isDesktop = maxWidth >= 960;
        final isTablet = maxWidth >= 600 && maxWidth < 960;
        final horizontalPad = isDesktop ? 24.0 : 16.0;

        final header = _buildHeaderRow(
          t: t,
          tracker: tracker,
          userName: user?.name ?? 'ຜູ້ໃຊ້',
          isToday: isToday,
          formattedDate: formattedDate,
        );

        final heroCard = _buildCalorieHeroCard(
          t: t,
          numberFmt: numberFmt,
          goal: goal,
          intake: intake,
          burned: burned,
          net: net,
          remaining: remaining,
          isOverGoal: isOverGoal,
          ringProgress: ringProgress,
          proteinCurrentG: proteinCurrentG,
          proteinGoalG: proteinGoalG,
          carbsCurrentG: carbsCurrentG,
          carbsGoalG: carbsGoalG,
          fatCurrentG: fatCurrentG,
          fatGoalG: fatGoalG,
        );

        final mealsSection = _buildMealsSection(
          t: t,
          numberFmt: numberFmt,
          goal: goal,
          intake: intake,
          mealBreakdown: mealBreakdown,
          dayFoodLogs: dayFoodLogs,
          crossAxisCount: isTablet ? 4 : 2,
        );

        final chartCard = _buildSevenDayChartCard(
          t: t,
          sevenDays: sevenDays,
          hasAny7DayData: hasAny7DayData,
          goal: goal,
        );

        final waterCard = _buildWaterTrackerCard(
          t: t,
          numberFmt: numberFmt,
          uid: uid,
          selectedDate: tracker.selectedDate,
        );

        final weightCard = _buildWeightTrackerCard(
          t: t,
          user: user,
          weightLogs: weightLogs,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            isDesktop ? 16 : 8,
            horizontalPad,
            28,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: 16),
                  if (isDesktop) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: heroCard),
                        const SizedBox(width: 20),
                        Expanded(flex: 7, child: mealsSection),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: chartCard),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const FreshSectionHeader(
                                title: 'ນ້ຳດື່ມ ແລະ ນ້ຳໜັກ',
                                subtitle:
                                    'ຕິດຕາມຄວາມສົດຊື່ນ ແລະ ພັດທະນາການຮ່າງກາຍ',
                              ),
                              const SizedBox(height: 12),
                              waterCard,
                              const SizedBox(height: 12),
                              weightCard,
                            ],
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    heroCard,
                    const SizedBox(height: 20),
                    mealsSection,
                    const SizedBox(height: 20),
                    chartCard,
                    const SizedBox(height: 20),
                    const FreshSectionHeader(
                      title: 'ນ້ຳດື່ມ ແລະ ນ້ຳໜັກ',
                      subtitle: 'ຕິດຕາມຄວາມສົດຊື່ນ ແລະ ພັດທະນາການຮ່າງກາຍ',
                    ),
                    const SizedBox(height: 12),
                    if (isTablet)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: waterCard),
                          const SizedBox(width: 12),
                          Expanded(child: weightCard),
                        ],
                      )
                    else ...[
                      waterCard,
                      const SizedBox(height: 12),
                      weightCard,
                    ],
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow({
    required FreshEnergyTokens t,
    required TrackerProvider tracker,
    required String userName,
    required bool isToday,
    required String formattedDate,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ສະບາຍດີ, $userName',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: t.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isToday ? 'ມື້ນີ້ • $formattedDate' : formattedDate,
                style: TextStyle(
                  fontSize: 13,
                  color: t.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'ມື້ກ່ອນໜ້າ',
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: t.textPrimary,
                ),
                onPressed: () => _shiftDate(tracker, -1),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'ເລືອກວັນທີ',
                icon: Icon(
                  Icons.calendar_today_rounded,
                  size: 17,
                  color: t.accentText,
                ),
                onPressed: () => _pickDate(tracker),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'ມື້ຖັດໄປ',
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: t.textPrimary,
                ),
                onPressed: () => _shiftDate(tracker, 1),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalorieHeroCard({
    required FreshEnergyTokens t,
    required NumberFormat numberFmt,
    required double goal,
    required double intake,
    required double burned,
    required double net,
    required double remaining,
    required bool isOverGoal,
    required double ringProgress,
    required double proteinCurrentG,
    required double proteinGoalG,
    required double carbsCurrentG,
    required double carbsGoalG,
    required double fatCurrentG,
    required double fatGoalG,
  }) {
    return FreshCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FreshSectionHeader(
            title: 'ພະລັງງານປະຈຳວັນ',
            subtitle: 'ສົມດຸນແຄລໍຣີ ແລະ ສານອາຫານຫຼັກ',
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: t.surfaceSubtle,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.border),
              ),
              child: Text(
                'ເປົ້າ ${numberFmt.format(goal.round())} kcal',
                style: t.numberStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: FreshCalorieRing(
              progress: ringProgress,
              isOverGoal: isOverGoal,
              bigValue: numberFmt.format(remaining.abs().round()),
              label: isOverGoal ? 'ເກີນເປົ້າໝາຍ' : 'ຍັງເຫຼືອມື້ນີ້',
              subLabel: 'kcal',
              size: 192,
            ),
          ),
          if (isOverGoal) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: t.tint(t.overGoal),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: t.overGoal.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.spa_rounded,
                    size: 18,
                    color: t.overGoalText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ເກີນເປົ້າ ${numberFmt.format(remaining.abs().round())} kcal — ລອງຍ່າງຜ່ອນຄາຍ ຫຼື ປັບມື້ຖັດໄປ',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.overGoalText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _CalorieStatPill(
                  icon: Icons.restaurant_rounded,
                  label: 'ຮັບເຂົ້າ',
                  value: numberFmt.format(intake.round()),
                  unit: 'kcal',
                  accentColor: t.accent,
                  textColor: t.accentText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CalorieStatPill(
                  icon: Icons.local_fire_department_rounded,
                  label: 'ເຜົາຜານ',
                  value: numberFmt.format(burned.round()),
                  unit: 'kcal',
                  accentColor: t.accentSecondary,
                  textColor: t.accentSecondaryText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CalorieStatPill(
                  icon: Icons.bolt_rounded,
                  label: 'ສຸດທິ',
                  value: numberFmt.format(net.round()),
                  unit: 'kcal',
                  accentColor: isOverGoal ? t.overGoal : t.accent,
                  textColor: isOverGoal ? t.overGoalText : t.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: t.border),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ສານອາຫານຫຼັກ (ຄາດຄະເນ)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: t.textPrimary,
                ),
              ),
              Text(
                '30% • 45% • 25%',
                style: t.numberStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: t.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MacroBarColumn(
                  label: 'ໂປຣຕີນ',
                  currentG: proteinCurrentG,
                  goalG: proteinGoalG,
                  barColor: t.accent,
                  labelColor: t.accentText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroBarColumn(
                  label: 'ຄາໂບໄຮເດຣດ',
                  currentG: carbsCurrentG,
                  goalG: carbsGoalG,
                  barColor: t.accentSecondary,
                  labelColor: t.accentSecondaryText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroBarColumn(
                  label: 'ໄຂມັນ',
                  currentG: fatCurrentG,
                  goalG: fatGoalG,
                  barColor: t.overGoal,
                  labelColor: t.overGoalText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMealsSection({
    required FreshEnergyTokens t,
    required NumberFormat numberFmt,
    required double goal,
    required double intake,
    required Map<String, double> mealBreakdown,
    required List<dynamic> dayFoodLogs,
    required int crossAxisCount,
  }) {
    const mealKeys = ['breakfast', 'lunch', 'dinner', 'snack'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FreshSectionHeader(
          title: 'ມື້ອາຫານມື້ນີ້',
          subtitle: dayFoodLogs.isEmpty
              ? 'ກົດ + ໃນແຕ່ລະມື້ເພື່ອບັນທຶກດ່ວນ'
              : '${dayFoodLogs.length} ລາຍການ • ${numberFmt.format(intake.round())} kcal',
        ),
        const SizedBox(height: 12),
        if (dayFoodLogs.isEmpty) ...[
          FreshEmptyState(
            icon: Icons.eco_rounded,
            title: 'ເລີ່ມຕົ້ນມື້ໃໝ່ຢ່າງສົດຊື່ນ!',
            subtitle:
                'ຍັງບໍ່ມີລາຍການອາຫານສຳລັບວັນນີ້ ກົດເພີ່ມມື້ທຳອິດດ້ານລຸ່ມໄດ້ເລີຍ',
            actionLabel: 'ເພີ່ມອາຫານເຊົ້າ',
            onAction: () => _showQuickAddFoodDialog('breakfast'),
          ),
          const SizedBox(height: 12),
        ],
        GridView.builder(
          itemCount: mealKeys.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 148,
          ),
          itemBuilder: (context, index) {
            final mealKey = mealKeys[index];
            final mealCals = mealBreakdown[mealKey] ?? 0.0;
            final count =
                dayFoodLogs.where((f) => f.mealType == mealKey).length;
            final mealTarget = mealKey == 'snack' ? goal * 0.15 : goal * 0.28;
            final mealColor = _mealColor(mealKey, t);
            final mealTextColor = _mealTextColor(mealKey, t);

            return FreshCard(
              padding: const EdgeInsets.all(14),
              onTap: () => _showQuickAddFoodDialog(mealKey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: t.tint(mealColor),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _mealIcon(mealKey),
                          size: 20,
                          color: mealTextColor,
                        ),
                      ),
                      Material(
                        color: t.tint(t.accent),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _showQuickAddFoodDialog(mealKey),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.add_rounded,
                              size: 18,
                              color: t.accentText,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _mealLabel(mealKey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: t.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment:
                                    CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    numberFmt.format(mealCals.round()),
                                    style: t.numberStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: t.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'kcal',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            count > 0 ? '$count ລາຍການ' : 'ວ່າງ',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 11,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FreshProgressBar(
                        value: mealTarget > 0 ? mealCals / mealTarget : 0,
                        color: mealColor,
                        height: 5,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSevenDayChartCard({
    required FreshEnergyTokens t,
    required List<DailyCalorieSummary> sevenDays,
    required bool hasAny7DayData,
    required double goal,
  }) {
    return FreshCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FreshSectionHeader(
            title: 'ແຄລໍຣີຍ້ອນຫຼັງ 7 ວັນ',
            subtitle: 'ປຽບທຽບພະລັງງານຮັບເຂົ້າ ແລະ ເຜົາຜານ',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(color: t.accent, label: 'ຮັບເຂົ້າ'),
              _LegendItem(color: t.overGoal, label: 'ເກີນເປົ້າ'),
              _LegendItem(color: t.accentSecondary, label: 'ເຜົາຜານ'),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasAny7DayData)
            FreshEmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'ຍັງບໍ່ມີສະຖິຕິ 7 ວັນຫຼ້າສຸດ',
              subtitle:
                  'ເມື່ອທ່ານບັນທຶກອາຫານ ຫຼື ການອອກກຳລັງກາຍ ກຣາຟສະຫຼຸບປະຈຳອາທິດຈະສະແດງຢູ່ນີ້',
              accentColor: t.accentSecondary,
            )
          else
            SizedBox(
              height: 215,
              child: _SevenDayBarChart(
                days: sevenDays,
                dailyGoal: goal,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWaterTrackerCard({
    required FreshEnergyTokens t,
    required NumberFormat numberFmt,
    required String uid,
    required String selectedDate,
  }) {
    return FreshCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: t.tint(t.water),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: t.waterText,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ຕິດຕາມນ້ຳດື່ມ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                    Text(
                      '${numberFmt.format(_waterGlasses * _mlPerGlass)} / ${numberFmt.format(_waterGoalGlasses * _mlPerGlass)} ml',
                      style: t.numberStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t.waterText,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SquareIconButton(
                    icon: Icons.remove_rounded,
                    tooltip: 'ຫຼຸດ 1 ແກ້ວ',
                    onTap: _waterGlasses > 0
                        ? () => _setWaterGlasses(
                              uid,
                              selectedDate,
                              _waterGlasses - 1,
                            )
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$_waterGlasses/$_waterGoalGlasses',
                      style: t.numberStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: t.textPrimary,
                      ),
                    ),
                  ),
                  _SquareIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'ເພີ່ມ 1 ແກ້ວ (250 ml)',
                    isPrimary: true,
                    accentColor: t.isDark ? t.water : t.waterText,
                    iconColor: t.isDark ? t.background : t.surface,
                    onTap: () => _setWaterGlasses(
                      uid,
                      selectedDate,
                      _waterGlasses + 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: List.generate(_waterGoalGlasses, (index) {
              final filled = index < _waterGlasses;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == _waterGoalGlasses - 1 ? 0 : 6,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _setWaterGlasses(
                      uid,
                      selectedDate,
                      filled && index == _waterGlasses - 1 ? index : index + 1,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      height: 28,
                      decoration: BoxDecoration(
                        color: filled
                            ? (t.isDark ? t.water : t.waterText)
                            : t.surfaceSubtle,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: filled
                              ? (t.isDark ? t.water : t.waterText)
                              : t.border,
                        ),
                      ),
                      child: Icon(
                        Icons.water_drop_rounded,
                        size: 14,
                        color: filled
                            ? (t.isDark ? t.background : t.surface)
                            : t.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightTrackerCard({
    required FreshEnergyTokens t,
    required dynamic user,
    required List<dynamic> weightLogs,
  }) {
    return FreshCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: t.tint(t.accent),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.monitor_weight_outlined,
                  color: t.accentText,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ພັດທະນາການນ້ຳໜັກ',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: t.textPrimary,
                      ),
                    ),
                    if (weightLogs.isNotEmpty)
                      Text(
                        'BMI ${weightLogs.last.bmi.toStringAsFixed(1)} • ${HealthCalculator.bmiCategory(weightLogs.last.bmi)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: t.accentText,
                        ),
                      )
                    else if (user != null)
                      Text(
                        'ປັດຈຸບັນ ${(user.weight as num).toStringAsFixed(1)} kg',
                        style: TextStyle(
                          fontSize: 12,
                          color: t.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: _showQuickWeightDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('ບັນທຶກ'),
                style: TextButton.styleFrom(
                  backgroundColor: t.tint(t.accent),
                  foregroundColor: t.accentText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (weightLogs.isEmpty)
            FreshEmptyState(
              icon: Icons.trending_up_rounded,
              title: 'ຍັງບໍ່ມີປະຫວັດນ້ຳໜັກ',
              subtitle:
                  'ບັນທຶກນ້ຳໜັກເປັນປະຈຳເພື່ອເບິ່ງກຣາຟພັດທະນາການ ແລະ ຄ່າ BMI ຂອງທ່ານ',
              actionLabel: 'ບັນທຶກນ້ຳໜັກທຳອິດ',
              onAction: _showQuickWeightDialog,
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  weightLogs.last.weight.toStringAsFixed(1),
                  style: t.numberStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: t.textPrimary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'kg',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
                const Spacer(),
                if (weightLogs.length >= 2)
                  _WeightDeltaBadge(
                    delta: weightLogs.last.weight -
                        weightLogs[weightLogs.length - 2].weight,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 165,
              child: _WeightLineChart(weightLogs: weightLogs),
            ),
          ],
        ],
      ),
    );
  }
}

class _CalorieStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color accentColor;
  final Color textColor;

  const _CalorieStatPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.accentColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: t.surfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: t.numberStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 10,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroBarColumn extends StatelessWidget {
  final String label;
  final double currentG;
  final double goalG;
  final Color barColor;
  final Color labelColor;

  const _MacroBarColumn({
    required this.label,
    required this.currentG,
    required this.goalG,
    required this.barColor,
    required this.labelColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final ratio = goalG > 0 ? (currentG / goalG).clamp(0.0, 1.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: labelColor,
            ),
          ),
        ),
        const SizedBox(height: 6),
        FreshProgressBar(
          value: ratio,
          color: barColor,
          height: 8,
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            '${currentG.round()}g / ${goalG.round()}g',
            style: t.numberStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: t.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SevenDayBarChart extends StatelessWidget {
  final List<DailyCalorieSummary> days;
  final double dailyGoal;

  const _SevenDayBarChart({
    required this.days,
    required this.dailyGoal,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    double maxVal = dailyGoal;
    for (final d in days) {
      if (d.intake > maxVal) maxVal = d.intake;
      if (d.burned > maxVal) maxVal = d.burned;
    }
    final chartMaxY = (maxVal * 1.18).clamp(500.0, 10000.0);

    return BarChart(
      BarChartData(
        maxY: chartMaxY,
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: t.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: dailyGoal,
              color: t.textSecondary.withValues(alpha: 0.5),
              strokeWidth: 1.2,
              dashArray: [5, 4],
            ),
          ],
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => t.isDark ? t.surfaceSubtle : t.textPrimary,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final kind = rodIndex == 0 ? 'ຮັບເຂົ້າ' : 'ເຜົາຜານ';
              return BarTooltipItem(
                '$kind\n${rod.toY.round()} kcal',
                TextStyle(
                  color: t.isDark ? t.textPrimary : t.surface,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == meta.max) return const SizedBox.shrink();
                return Text(
                  value >= 1000
                      ? '${(value / 1000).toStringAsFixed(1)}k'
                      : value.round().toString(),
                  style: t.numberStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= days.length) {
                  return const SizedBox.shrink();
                }
                final isLast = idx == days.length - 1;
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    days[idx].label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isLast ? FontWeight.w800 : FontWeight.w600,
                      color: isLast ? t.textPrimary : t.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(days.length, (i) {
          final d = days[i];
          final intakeOver = d.intake > dailyGoal;
          return BarChartGroupData(
            x: i,
            barsSpace: 4,
            barRods: [
              BarChartRodData(
                toY: d.intake,
                color: intakeOver ? t.overGoal : t.accent,
                width: 10,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
              BarChartRodData(
                toY: d.burned,
                color: t.accentSecondary,
                width: 10,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(6),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _WeightLineChart extends StatelessWidget {
  final List<dynamic> weightLogs;

  const _WeightLineChart({required this.weightLogs});

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final weights = weightLogs.map((e) => (e.weight as num).toDouble()).toList();
    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final pad = ((maxW - minW) * 0.25).clamp(1.5, 5.0);

    return LineChart(
      LineChartData(
        minY: (minW - pad).floorToDouble(),
        maxY: (maxW + pad).ceilToDouble(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: t.border,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => t.isDark ? t.surfaceSubtle : t.textPrimary,
            tooltipBorderRadius: BorderRadius.circular(10),
            getTooltipItems: (spots) => spots.map((spot) {
              return LineTooltipItem(
                '${spot.y.toStringAsFixed(1)} kg',
                TextStyle(
                  color: t.isDark ? t.textPrimary : t.surface,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(0),
                style: t.numberStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: t.textSecondary,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= weightLogs.length) {
                  return const SizedBox.shrink();
                }
                final raw = weightLogs[idx].date as String;
                final short = raw.length >= 10 ? raw.substring(5) : raw;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    short,
                    style: t.numberStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: t.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            curveSmoothness: 0.3,
            color: t.accent,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: t.tint(t.accent, opacity: t.isDark ? 0.16 : 0.12),
            ),
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                radius: 4.5,
                color: t.accent,
                strokeWidth: 2,
                strokeColor: t.surface,
              ),
            ),
            spots: List.generate(
              weightLogs.length,
              (i) => FlSpot(i.toDouble(), (weightLogs[i].weight as num).toDouble()),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightDeltaBadge extends StatelessWidget {
  final double delta;

  const _WeightDeltaBadge({required this.delta});

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final isUp = delta > 0.05;
    final isDown = delta < -0.05;
    final color = isUp ? t.overGoal : t.accent;
    final textColor = isUp ? t.overGoalText : t.accentText;
    final sign = delta > 0 ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: t.tint(color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp
                ? Icons.north_east_rounded
                : isDown
                    ? Icons.south_east_rounded
                    : Icons.horizontal_rule_rounded,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            '$sign${delta.toStringAsFixed(1)} kg',
            style: t.numberStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: t.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool isPrimary;
  final Color? accentColor;
  final Color? iconColor;

  const _SquareIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.isPrimary = false,
    this.accentColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    final enabled = onTap != null;
    final bg = isPrimary
        ? (accentColor ?? t.accentButton)
        : t.surfaceSubtle;
    final fg = isPrimary
        ? (iconColor ?? t.onAccentButton)
        : (enabled ? t.textPrimary : t.textSecondary.withValues(alpha: 0.4));

    return Tooltip(
      message: tooltip,
      child: Material(
        color: enabled ? bg : t.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: isPrimary ? null : Border.all(color: t.border),
            ),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      ),
    );
  }
}

class _QuickAddFoodDialog extends StatefulWidget {
  final String initialMealType;
  final String Function(String) mealLabel;

  const _QuickAddFoodDialog({
    required this.initialMealType,
    required this.mealLabel,
  });

  @override
  State<_QuickAddFoodDialog> createState() => _QuickAddFoodDialogState();
}

class _QuickAddFoodDialogState extends State<_QuickAddFoodDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _calCtrl = TextEditingController();
  late String _mealType;
  late List<Map<String, dynamic>> _presets;

  @override
  void initState() {
    super.initState();
    _mealType = widget.initialMealType;
    _presets = [
      ...HealthCalculator.presetFoods
          .where((f) => f['meal'] == widget.initialMealType),
      ...HealthCalculator.presetFoods
          .where((f) => f['meal'] != widget.initialMealType),
    ];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _calCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return AlertDialog(
      title: Text('ເພີ່ມ${widget.mealLabel(_mealType)}'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'ເລືອກອາຫານດ່ວນ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 112),
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _presets.map((item) {
                        return ActionChip(
                          label: Text(
                            '${item['name']} (${item['calories']})',
                          ),
                          onPressed: () {
                            setState(() {
                              _nameCtrl.text = item['name'] as String;
                              _calCtrl.text =
                                  (item['calories'] as num).toString();
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                FreshLabeledField(
                  label: 'ຊື່ອາຫານ',
                  child: TextFormField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'ເຊັ່ນ: ເຂົ້າຜັດ, ສະຫຼັດ',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'ກະລຸນາປ້ອນຊື່ອາຫານ'
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                FreshLabeledField(
                  label: 'ຄາບອາຫານ',
                  child: DropdownButtonFormField<String>(
                    initialValue: _mealType,
                    dropdownColor: t.surface,
                    items: const ['breakfast', 'lunch', 'dinner', 'snack']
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
            await tracker.addFood(
              foodName: _nameCtrl.text.trim(),
              mealType: _mealType,
              calories: double.parse(_calCtrl.text),
            );
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('ເພີ່ມ'),
        ),
      ],
    );
  }
}

class _QuickWeightDialog extends StatefulWidget {
  final double? initialWeight;

  const _QuickWeightDialog({this.initialWeight});

  @override
  State<_QuickWeightDialog> createState() => _QuickWeightDialogState();
}

class _QuickWeightDialogState extends State<_QuickWeightDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _weightCtrl;

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(
      text: widget.initialWeight != null
          ? widget.initialWeight!.toStringAsFixed(1)
          : '',
    );
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fresh;
    return AlertDialog(
      title: const Text('ບັນທຶກນ້ຳໜັກມື້ນີ້'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Form(
          key: _formKey,
          child: FreshLabeledField(
            label: 'ນ້ຳໜັກ (kg)',
            child: TextFormField(
              controller: _weightCtrl,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: t.numberStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                hintText: '65.0',
                suffixText: 'kg',
              ),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n <= 0 || n > 400) {
                  return 'ກະລຸນາປ້ອນນ້ຳໜັກໃຫ້ຖືກຕ້ອງ';
                }
                return null;
              },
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
            final auth = context.read<AuthProvider>();
            final tracker = context.read<TrackerProvider>();
            final user = auth.userProfile;
            final newWeight = double.parse(_weightCtrl.text);
            final height = user?.height ?? 170.0;
            final bmi = HealthCalculator.calculateBmi(newWeight, height);
            await tracker.addWeightLog(
              weight: newWeight,
              bmi: bmi,
              date: tracker.selectedDate,
            );
            if (user != null) {
              await auth.updateProfile(user.copyWith(weight: newWeight));
            }
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('ບັນທຶກ'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../models/category_model.dart';
import '../../providers/expense_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../utils/icon_helper.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import '../income/income_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final currencyFormat = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );
  String _selectedPeriod = 'This Month';
  final List<String> _periods = [
    'This Week',
    'This Month',
    'Last 30 Days',
    'All Time',
  ];
  DateTimeRange? _customRange;

  Future<void> _chooseCustomRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10, 12, 31),
      initialDateRange:
          _customRange ??
          DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: DateTime(now.year, now.month, now.day),
          ),
    );
    if (selected != null && mounted) {
      setState(() {
        _customRange = selected;
        _selectedPeriod = 'Custom Range';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final expProv = context.watch<ExpenseProvider>();
    final catProv = context.watch<CategoryProvider>();
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;

    final now = DateTime.now();
    var filteredExpenses = expProv.expenses;
    var filteredIncomes = expProv.incomes;

    if (_selectedPeriod == 'Custom Range' && _customRange != null) {
      final start = DateTime(
        _customRange!.start.year,
        _customRange!.start.month,
        _customRange!.start.day,
      );
      final end = DateTime(
        _customRange!.end.year,
        _customRange!.end.month,
        _customRange!.end.day + 1,
      );
      filteredExpenses = filteredExpenses
          .where(
            (e) =>
                !e.expenseDate.isBefore(start) && e.expenseDate.isBefore(end),
          )
          .toList();
      filteredIncomes = filteredIncomes
          .where(
            (income) =>
                !income.incomeDate.isBefore(start) &&
                income.incomeDate.isBefore(end),
          )
          .toList();
    } else if (_selectedPeriod == 'This Week') {
      filteredExpenses = filteredExpenses.where((e) {
        final diff = now.difference(e.expenseDate).inDays;
        return diff >= 0 && diff <= 7;
      }).toList();
      filteredIncomes = filteredIncomes.where((income) {
        final diff = now.difference(income.incomeDate).inDays;
        return diff >= 0 && diff <= 7;
      }).toList();
    } else if (_selectedPeriod == 'This Month') {
      filteredExpenses = filteredExpenses
          .where(
            (e) =>
                e.expenseDate.month == now.month &&
                e.expenseDate.year == now.year,
          )
          .toList();
      filteredIncomes = filteredIncomes
          .where(
            (income) =>
                income.incomeDate.month == now.month &&
                income.incomeDate.year == now.year,
          )
          .toList();
    } else if (_selectedPeriod == 'Last 30 Days') {
      filteredExpenses = filteredExpenses.where((e) {
        final diff = now.difference(e.expenseDate).inDays;
        return diff >= 0 && diff <= 30;
      }).toList();
      filteredIncomes = filteredIncomes.where((income) {
        final diff = now.difference(income.incomeDate).inDays;
        return diff >= 0 && diff <= 30;
      }).toList();
    }

    final double totalAmount = filteredExpenses.fold(
      0.0,
      (sum, e) => sum + e.amount,
    );
    final double totalIncome = filteredIncomes.fold(
      0.0,
      (sum, income) => sum + income.amount,
    );
    final double netCashFlow = totalIncome - totalAmount;
    final int count = filteredExpenses.length;
    final double avgExpense = count > 0 ? (totalAmount / count) : 0.0;
    final int voiceCount = filteredExpenses.where((e) => e.isVoiceEntry).length;

    // Payment distribution
    final Map<String, double> paymentMethods = {};
    final Map<int, double> categoryDistribution = {};
    final Map<String, double> incomeSources = {};

    for (var exp in filteredExpenses) {
      paymentMethods[exp.paymentMethod] =
          (paymentMethods[exp.paymentMethod] ?? 0.0) + exp.amount;
      categoryDistribution[exp.categoryId] =
          (categoryDistribution[exp.categoryId] ?? 0.0) + exp.amount;
    }
    for (final income in filteredIncomes) {
      incomeSources[income.source] =
          (incomeSources[income.source] ?? 0.0) + income.amount;
    }
    final topExpense = categoryDistribution.entries.isEmpty
        ? null
        : categoryDistribution.entries.reduce(
            (a, b) => a.value >= b.value ? a : b,
          );
    final topIncome = incomeSources.entries.isEmpty
        ? null
        : incomeSources.entries.reduce((a, b) => a.value >= b.value ? a : b);
    final rankedIncomeSources = incomeSources.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final chartMax = totalAmount > totalIncome ? totalAmount : totalIncome;

    String getPeriodLabel(String p) {
      switch (p) {
        case 'This Week':
          return AppStrings.periodThisWeek(isTa);
        case 'This Month':
          return AppStrings.periodThisMonth(isTa);
        case 'Last 30 Days':
          return AppStrings.periodLast30Days(isTa);
        case 'All Time':
          return AppStrings.periodAllTime(isTa);
        case 'Custom Range':
          return isTa ? 'தேதி வரம்பு' : 'Date range';
        default:
          return p;
      }
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(context, size: 36, isTamil: isTa),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.analyticsTitle(isTa),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: isTa ? 'வருமானப் பட்டியல்' : 'Income Transactions',
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFDCFCE7),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.south_west_rounded,
                color: Color(0xFF16A34A),
                size: 20,
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const IncomeScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ExpenseBackground(
        showFloatingElements: true,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period Filter Chips (Pill Selector)
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _periods.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    if (idx == _periods.length) {
                      final isSelected = _selectedPeriod == 'Custom Range';
                      final rangeLabel = _customRange == null
                          ? (isTa ? 'தேதி வரம்பு' : 'Date range')
                          : '${DateFormat('dd MMM').format(_customRange!.start)} - ${DateFormat('dd MMM').format(_customRange!.end)}';
                      return ChoiceChip(
                        avatar: Icon(
                          Icons.date_range_rounded,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        label: Text(rangeLabel),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.cardBorder,
                        ),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (_) => _chooseCustomRange(),
                      );
                    }
                    final p = _periods[idx];
                    final isSelected = _selectedPeriod == p;
                    return ChoiceChip(
                      label: Text(getPeriodLabel(p)),
                      selected: isSelected,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.cardBorder,
                      ),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 12,
                      ),
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            _selectedPeriod = p;
                            _customRange = null;
                          });
                        }
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),

              // Summary Highlight Cards (2x3 Grid matching Analytics Card Design)
              Row(
                children: [
                  Expanded(
                    child: _buildReportCard(
                      title: AppStrings.totalSpending(isTa),
                      value: currencyFormat.format(totalAmount),
                      icon: Icons.account_balance_wallet_rounded,
                      color: AppColors.primary,
                      bgColor: const Color(0xFFF3E8FF),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildReportCard(
                      title: isTa ? 'மொத்த வருமானம்' : 'Total Income',
                      value: currencyFormat.format(totalIncome),
                      icon: Icons.south_west_rounded,
                      color: const Color(0xFF16A34A),
                      bgColor: const Color(0xFFDCFCE7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildReportCard(
                      title: isTa ? 'நிகர இருப்பு' : 'Net Balance',
                      value:
                          '${netCashFlow >= 0 ? "+" : "-"} ${currencyFormat.format(netCashFlow.abs())}',
                      icon: Icons.savings_rounded,
                      color: netCashFlow >= 0
                          ? const Color(0xFF0284C7)
                          : AppColors.danger,
                      bgColor: netCashFlow >= 0
                          ? const Color(0xFFE0F2FE)
                          : const Color(0xFFFFE4E6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildReportCard(
                      title: AppStrings.avgPerEntry(isTa),
                      value: currencyFormat.format(avgExpense),
                      icon: Icons.trending_up_rounded,
                      color: const Color(0xFFD97706),
                      bgColor: const Color(0xFFFEF3C7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildReportCard(
                      title: AppStrings.transactionsStat(isTa),
                      value: AppStrings.itemsCount(count, isTa),
                      icon: Icons.receipt_long_rounded,
                      color: const Color(0xFF0284C7),
                      bgColor: const Color(0xFFE0F2FE),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildReportCard(
                      title: AppStrings.voiceEntriesStat(isTa),
                      value: AppStrings.spokenCount(voiceCount, isTa),
                      icon: Icons.mic_rounded,
                      color: AppColors.voicePink,
                      bgColor: const Color(0xFFFCE7F3),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Highest Expense & Top Income Insight Cards (Matches App Card Design)
              _buildInsightCard(
                title: isTa ? 'அதிக செலவு வகை' : 'Highest Expense Category',
                name: topExpense == null
                    ? (isTa ? 'தரவு இல்லை' : 'No expenses')
                    : AppStrings.categoryName(
                        catProv.categories
                            .firstWhere(
                              (c) => c.id == topExpense.key,
                              orElse: () => CategoryModel(
                                id: topExpense.key,
                                name:
                                    filteredExpenses
                                        .firstWhere(
                                          (e) => e.categoryId == topExpense.key,
                                          orElse: () => filteredExpenses.first,
                                        )
                                        .categoryName ??
                                    'Other',
                              ),
                            )
                            .name,
                        isTa,
                      ),
                amount: topExpense?.value,
                icon: Icons.trending_down_rounded,
                color: AppColors.danger,
                bgColor: const Color(0xFFFFE4E6),
              ),
              const SizedBox(height: 10),
              _buildInsightCard(
                title: isTa ? 'அதிக வருமான மூலம்' : 'Top Income Source',
                name: topIncome?.key ??
                    (isTa ? 'தரவு இல்லை' : 'No income'),
                amount: topIncome?.value,
                icon: Icons.trending_up_rounded,
                color: const Color(0xFF16A34A),
                bgColor: const Color(0xFFDCFCE7),
              ),
              const SizedBox(height: 24),

              // Compare the actual income and expense totals for this period.
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C5CE7).withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            isTa ? 'வருமானம் vs செலவு' : 'Income vs expense',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6C5CE7),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isTa ? 'செலவு' : 'Expense',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF059669),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isTa ? 'வருமானம்' : 'Income',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 180,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: chartMax <= 0 ? 1 : chartMax * 1.2,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, meta) {
                                  final idx = val.toInt();
                                  if (idx == 0 || idx == 1) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        idx == 0
                                            ? (isTa ? 'செலவு' : 'Expense')
                                            : (isTa ? 'வருமானம்' : 'Income'),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ),
                          ),
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          barGroups: [
                            _makeFlowGroupData(
                              0,
                              totalAmount,
                              AppColors.primary,
                            ),
                            _makeFlowGroupData(
                              1,
                              totalIncome,
                              const Color(0xFF16A34A),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Category Breakdown Section
              Text(
                AppStrings.categoryDistribution(isTa),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              if (categoryDistribution.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 170,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                            sections: categoryDistribution.entries.map((entry) {
                              final cat = catProv.categories.firstWhere(
                                (c) => c.id == entry.key,
                                orElse: () =>
                                    CategoryModel(id: entry.key, name: 'Other'),
                              );
                              final color = IconHelper.parseColor(cat.color);
                              final pct = totalAmount > 0
                                  ? (entry.value / totalAmount) * 100
                                  : 0.0;

                              return PieChartSectionData(
                                color: color,
                                value: entry.value,
                                title: '${pct.toStringAsFixed(0)}%',
                                radius: 42,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...categoryDistribution.entries.map((entry) {
                        final cat = catProv.categories.firstWhere(
                          (c) => c.id == entry.key,
                          orElse: () =>
                              CategoryModel(id: entry.key, name: 'Other'),
                        );
                        final color = IconHelper.parseColor(cat.color);
                        final pct = totalAmount > 0
                            ? (entry.value / totalAmount) * 100
                            : 0.0;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6.0),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  AppStrings.categoryName(cat.name, isTa),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '${pct.toStringAsFixed(1)}% (${currencyFormat.format(entry.value)})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              const SizedBox(height: 24),

              // Income Sources Distribution (Matches Category & Payment Breakdown UI 100%)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isTa ? 'வருமான மூலங்கள்' : 'Income Sources Breakdown',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const IncomeScreen(),
                        ),
                      );
                    },
                    child: Text(
                      isTa ? '+ வருமானம் சேர்' : '+ Add Income',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (rankedIncomeSources.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 165,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                            sections: rankedIncomeSources.map((entry) {
                              final meta = IncomeSourceMeta.resolve(entry.key);
                              final pct = totalIncome > 0
                                  ? (entry.value / totalIncome) * 100
                                  : 0.0;
                              return PieChartSectionData(
                                color: meta.color,
                                value: entry.value,
                                title: '${pct.toStringAsFixed(0)}%',
                                radius: 40,
                                titleStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...rankedIncomeSources.map((entry) {
                        final meta = IncomeSourceMeta.resolve(entry.key);
                        final ratio = totalIncome > 0
                            ? entry.value / totalIncome
                            : 0.0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: meta.color.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  meta.icon,
                                  color: meta.color,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            entry.key,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${currencyFormat.format(entry.value)} (${(ratio * 100).toStringAsFixed(0)}%)',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF16A34A),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio.clamp(0.0, 1.0),
                                        backgroundColor:
                                            const Color(0xFFF3F0FC),
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          meta.color,
                                        ),
                                        minHeight: 5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Center(
                    child: Text(
                      isTa
                          ? 'இந்த காலத்திற்கு வருமான பதிவுகள் இல்லை'
                          : 'No income recorded for this period',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              const SizedBox(height: 24),

              // Payment Method Distribution
              Text(
                AppStrings.paymentModeBreakdown(isTa),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              if (paymentMethods.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: paymentMethods.entries.map((entry) {
                      final pct = totalAmount > 0
                          ? (entry.value / totalAmount)
                          : 0.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    AppStrings.paymentMethod(entry.key, isTa),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                      fontSize: 13,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${currencyFormat.format(entry.value)} (${(pct * 100).toStringAsFixed(0)}%)',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct,
                                backgroundColor: const Color(0xFFF3F0FC),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeFlowGroupData(int x, double amount, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: amount,
          color: color,
          width: 28,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }

  Widget _buildInsightCard({
    required String title,
    required String name,
    required double? amount,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (amount != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                currencyFormat.format(amount),
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReportCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

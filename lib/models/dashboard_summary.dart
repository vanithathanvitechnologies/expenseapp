import 'category_model.dart';
import 'expense_model.dart';

class DashboardSummary {
  final double todayExpense;
  final int todayCount;
  final double weeklyExpense;
  final int weeklyCount;
  final double monthlyExpense;
  final int monthlyCount;
  final List<CategoryModel> categoryWise;
  final List<ExpenseModel> recentExpenses;

  DashboardSummary({
    this.todayExpense = 0.0,
    this.todayCount = 0,
    this.weeklyExpense = 0.0,
    this.weeklyCount = 0,
    this.monthlyExpense = 0.0,
    this.monthlyCount = 0,
    this.categoryWise = const [],
    this.recentExpenses = const [],
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    var catList = <CategoryModel>[];
    if (json['category_wise'] is List) {
      catList = (json['category_wise'] as List)
          .map((c) => CategoryModel.fromJson(c as Map<String, dynamic>))
          .toList();
    }

    var recList = <ExpenseModel>[];
    if (json['recent_expenses'] is List) {
      recList = (json['recent_expenses'] as List)
          .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
          .where((e) => !e.title.startsWith('SUB_USER:'))
          .toList();
    }

    return DashboardSummary(
      todayExpense: double.tryParse(json['today_expense']?.toString() ?? '0') ?? 0.0,
      todayCount: int.tryParse(json['today_count']?.toString() ?? '0') ?? 0,
      weeklyExpense: double.tryParse(json['weekly_expense']?.toString() ?? '0') ?? 0.0,
      weeklyCount: int.tryParse(json['weekly_count']?.toString() ?? '0') ?? 0,
      monthlyExpense: double.tryParse(json['monthly_expense']?.toString() ?? '0') ?? 0.0,
      monthlyCount: int.tryParse(json['monthly_count']?.toString() ?? '0') ?? 0,
      categoryWise: catList,
      recentExpenses: recList,
    );
  }
}

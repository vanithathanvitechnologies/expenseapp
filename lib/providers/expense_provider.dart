import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../models/dashboard_summary.dart';
import '../models/category_model.dart';
import '../models/income_model.dart';
import '../api/api_service.dart';

class ExpenseProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<ExpenseModel> _expenses = [];
  List<IncomeModel> _incomes = [];
  DashboardSummary _dashboardSummary = DashboardSummary();
  bool _isLoading = false;
  String? _errorMessage;
  String? _incomeErrorMessage;
  int _currentUserId = 1;

  // Filter states
  String _searchQuery = '';
  int? _selectedCategoryId;
  DateTime? _startDate;
  DateTime? _endDate;

  List<ExpenseModel> get expenses => _expenses;
  List<IncomeModel> get incomes => _incomes;
  DashboardSummary get dashboardSummary => _dashboardSummary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get incomeErrorMessage => _incomeErrorMessage;
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  // Metric helpers
  double get todayExpenseTotal {
    final now = DateTime.now();
    return _expenses
        .where((e) =>
            e.expenseDate.year == now.year &&
            e.expenseDate.month == now.month &&
            e.expenseDate.day == now.day)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get thisWeekExpenseTotal {
    final now = DateTime.now();
    return _expenses.where((e) {
      final diff = now.difference(e.expenseDate).inDays;
      return diff >= 0 && diff <= 7;
    }).fold(0.0, (sum, e) => sum + e.amount);
  }

  double get thisMonthExpenseTotal {
    final now = DateTime.now();
    return _expenses
        .where((e) => e.expenseDate.year == now.year && e.expenseDate.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get thisMonthIncomeTotal {
    final now = DateTime.now();
    return _incomes
        .where((income) =>
            income.incomeDate.year == now.year &&
            income.incomeDate.month == now.month)
        .fold(0.0, (sum, income) => sum + income.amount);
  }

  Map<int, double> get categoryBreakdown {
    final map = <int, double>{};
    final now = DateTime.now();
    for (var exp in _expenses) {
      if (exp.expenseDate.month == now.month && exp.expenseDate.year == now.year) {
        map[exp.categoryId] = (map[exp.categoryId] ?? 0.0) + exp.amount;
      }
    }
    return map;
  }

  Future<void> fetchDashboard({int userId = 1}) async {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _expenses = [];
      _incomes = [];
      _dashboardSummary = DashboardSummary();
    }
    _isLoading = true;
    notifyListeners();

    final res = await _api.getDashboardSummary(userId: userId);
    if (res.success && res.data != null) {
      _dashboardSummary = res.data!;
    } else {
      _dashboardSummary = DashboardSummary();
      _errorMessage = res.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchExpenses({
    int userId = 1,
    String? search,
    int? categoryId,
    String? startDate,
    String? endDate,
  }) async {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _expenses = [];
      _incomes = [];
      _dashboardSummary = DashboardSummary();
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _api.getExpenses(
      userId: userId,
      search: search ?? _searchQuery,
      categoryId: categoryId ?? _selectedCategoryId,
      startDate: startDate,
      endDate: endDate,
    );

    _isLoading = false;
    if (res.success && res.data != null) {
      _expenses = res.data!;
    } else {
      _expenses = [];
      _errorMessage = res.message;
    }
    notifyListeners();
  }

  Future<void> fetchIncomes({int userId = 1}) async {
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _expenses = [];
      _incomes = [];
      _dashboardSummary = DashboardSummary();
    }
    _incomeErrorMessage = null;
    final res = await _api.getIncomes(userId: userId);
    if (res.success && res.data != null) {
      _incomes = res.data!;
    } else {
      _incomes = [];
      _incomeErrorMessage = res.message;
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    fetchExpenses(userId: _currentUserId, search: query);
  }

  void setCategoryFilter(int? categoryId) {
    _selectedCategoryId = categoryId;
    fetchExpenses(userId: _currentUserId, categoryId: categoryId);
  }

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    fetchExpenses(
      userId: _currentUserId,
      startDate: start != null ? "${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')}" : null,
      endDate: end != null ? "${end.year}-${end.month.toString().padLeft(2, '0')}-${end.day.toString().padLeft(2, '0')}" : null,
    );
  }

  Future<bool> addExpense(ExpenseModel expense, {List<CategoryModel> categories = const []}) async {
    _isLoading = true;
    notifyListeners();

    final res = await _api.addExpense(expense);
    _isLoading = false;

    if (res.success && res.data != null) {
      _expenses.insert(0, res.data!);
      await fetchDashboard(userId: expense.userId);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateExpense(ExpenseModel expense) async {
    _isLoading = true;
    notifyListeners();

    final res = await _api.updateExpense(expense);
    _isLoading = false;

    if (res.success && res.data != null) {
      final idx = _expenses.indexWhere((e) => e.id == expense.id);
      if (idx != -1) {
        _expenses[idx] = res.data!;
      }
      await fetchDashboard(userId: expense.userId);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteExpense(int id, {int userId = 1}) async {
    _isLoading = true;
    notifyListeners();

    final res = await _api.deleteExpense(id, userId: userId);
    _isLoading = false;

    if (res.success) {
      _expenses.removeWhere((e) => e.id == id);
      await fetchDashboard(userId: userId);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addIncome(IncomeModel income) async {
    _isLoading = true;
    _incomeErrorMessage = null;
    notifyListeners();
    final res = await _api.addIncome(income);
    _isLoading = false;
    if (res.success && res.data != null) {
      _incomes.insert(0, res.data!);
      notifyListeners();
      return true;
    }
    _incomeErrorMessage = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> updateIncome(IncomeModel income) async {
    _isLoading = true;
    _incomeErrorMessage = null;
    notifyListeners();
    final res = await _api.updateIncome(income);
    _isLoading = false;
    if (res.success && res.data != null) {
      final index = _incomes.indexWhere((item) => item.id == income.id);
      if (index != -1) {
        _incomes[index] = res.data!;
      }
      notifyListeners();
      return true;
    }
    _incomeErrorMessage = res.message;
    notifyListeners();
    return false;
  }

  Future<bool> deleteIncome(int id, {int userId = 1}) async {
    _isLoading = true;
    _incomeErrorMessage = null;
    notifyListeners();
    final res = await _api.deleteIncome(id, userId: userId);
    _isLoading = false;
    if (res.success) {
      _incomes.removeWhere((income) => income.id == id);
      notifyListeners();
      return true;
    }
    _incomeErrorMessage = res.message;
    notifyListeners();
    return false;
  }
}

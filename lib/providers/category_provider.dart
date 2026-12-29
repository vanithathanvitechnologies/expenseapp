import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../api/api_service.dart';

class CategoryProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<CategoryModel> _categories = [];
  List<CategoryModel> _incomeCategories = [];
  bool _isLoading = false;
  String? _errorMessage;
  int? _loadedUserId;

  List<CategoryModel> get categories => _categories;

  List<CategoryModel> get incomeCategories => _incomeCategories;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int? get loadedUserId => _loadedUserId;

  Future<void> fetchCategories({int userId = 1}) async {
    if (_loadedUserId != userId) {
      _categories = [];
      _incomeCategories = [];
    }
    _loadedUserId = userId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _api.getCategories(userId: userId);
    final incRes = await _api.getIncomeCategories(userId: userId);
    _isLoading = false;

    if (res.success && res.data != null) {
      _categories = res.data!;
    } else {
      _categories = [];
      _errorMessage = res.message;
    }

    if (incRes.success && incRes.data != null) {
      _incomeCategories = incRes.data!;
    } else {
      _incomeCategories = [];
    }

    notifyListeners();
  }

  Future<CategoryModel?> createCategory(
    CategoryModel category, {
    int userId = 1,
  }) async {
    _isLoading = true;
    notifyListeners();

    if (category.type == 'income') {
      final res = await _api.addIncomeCategory(category, userId: userId);
      _isLoading = false;
      if (res.success && res.data != null) {
        _incomeCategories.add(res.data!);
        notifyListeners();
        return res.data;
      }
      _errorMessage = res.message;
      notifyListeners();
      return null;
    }

    final res = await _api.addCategory(category, userId: userId);
    _isLoading = false;

    if (res.success && res.data != null) {
      _categories.add(res.data!);
      notifyListeners();
      return res.data;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return null;
    }
  }

  Future<bool> addCategory(CategoryModel category, {int userId = 1}) async {
    final cat = await createCategory(category, userId: userId);
    return cat != null;
  }

  Future<bool> updateCategory(CategoryModel category) async {
    _isLoading = true;
    notifyListeners();

    if (category.type == 'income') {
      final res = await _api.updateIncomeCategory(category);
      _isLoading = false;
      if (res.success && res.data != null) {
        final idx = _incomeCategories.indexWhere((c) => c.id == category.id);
        if (idx != -1) {
          _incomeCategories[idx] = res.data!;
        }
        notifyListeners();
        return true;
      }
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }

    final res = await _api.updateCategory(category);
    _isLoading = false;

    if (res.success && res.data != null) {
      final idx = _categories.indexWhere((c) => c.id == category.id);
      if (idx != -1) {
        _categories[idx] = res.data!;
      }
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(int id) async {
    _isLoading = true;
    notifyListeners();

    final res = await _api.deleteCategory(id);
    _isLoading = false;

    if (res.success) {
      _categories.removeWhere((c) => c.id == id);
      _incomeCategories.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } else {
      _errorMessage = res.message;
      notifyListeners();
      return false;
    }
  }
}

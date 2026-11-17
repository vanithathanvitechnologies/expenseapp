import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';
import '../models/dashboard_summary.dart';
import '../models/user_model.dart';
import 'api_config.dart';
import 'api_endpoints.dart';

class ApiResponse<T> {
  final bool success;
  final T? data;
  final String message;
  final String? errorCode;

  ApiResponse({
    required this.success,
    this.data,
    required this.message,
    this.errorCode,
  });
}

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Default expense categories available to every user by default
  static final List<CategoryModel> defaultExpenseCategories = [
    CategoryModel(id: 1, name: 'Food & Dining', icon: 'restaurant', color: '#FF5722', budgetLimit: 10000),
    CategoryModel(id: 2, name: 'Transport & Fuel', icon: 'directions_car', color: '#2196F3', budgetLimit: 5000),
    CategoryModel(id: 3, name: 'Groceries & Mart', icon: 'shopping_cart', color: '#4CAF50', budgetLimit: 8000),
    CategoryModel(id: 4, name: 'Bills & Utilities', icon: 'receipt_long', color: '#9C27B0', budgetLimit: 4000),
    CategoryModel(id: 5, name: 'Shopping & Clothes', icon: 'shopping_bag', color: '#E91E63', budgetLimit: 6000),
    CategoryModel(id: 6, name: 'Health & Medical', icon: 'medical_services', color: '#F44336', budgetLimit: 3000),
    CategoryModel(id: 7, name: 'Entertainment & Movies', icon: 'movie', color: '#FF9800', budgetLimit: 3000),
    CategoryModel(id: 8, name: 'Education & Courses', icon: 'school', color: '#00BCD4', budgetLimit: 5000),
    CategoryModel(id: 9, name: 'Employee & Salary', icon: 'badge', color: '#6366F1', budgetLimit: 50000),
    CategoryModel(id: 10, name: 'Others', icon: 'more_horiz', color: '#607D8B', budgetLimit: 2000),
  ];

  // Default income categories available to every user by default
  static final List<CategoryModel> defaultIncomeCategories = [
    CategoryModel(id: 101, name: 'Monthly Salary', icon: 'payments', color: '#16A34A', type: 'income', budgetLimit: 50000),
    CategoryModel(id: 102, name: 'Business & Sales', icon: 'storefront', color: '#6C5CE7', type: 'income', budgetLimit: 30000),
    CategoryModel(id: 103, name: 'Freelance & Project', icon: 'laptop_mac', color: '#0284C7', type: 'income', budgetLimit: 20000),
    CategoryModel(id: 104, name: 'Investment & Interest', icon: 'trending_up', color: '#D97706', type: 'income', budgetLimit: 10000),
    CategoryModel(id: 105, name: 'Rental Income', icon: 'home', color: '#9333EA', type: 'income', budgetLimit: 15000),
    CategoryModel(id: 106, name: 'Bonus & Commission', icon: 'card_giftcard', color: '#EC4899', type: 'income', budgetLimit: 10000),
    CategoryModel(id: 107, name: 'Other Income', icon: 'account_balance_wallet', color: '#0D9488', type: 'income', budgetLimit: 5000),
  ];

  // In-memory fallback mock repository (so app works out of the box before user enters live baseUrl)
  final List<CategoryModel> _mockCategories = List<CategoryModel>.from(defaultExpenseCategories);
  final List<CategoryModel> _mockIncomeCategories = List<CategoryModel>.from(defaultIncomeCategories);

  late final List<ExpenseModel> _mockExpenses = [
    ExpenseModel(
      id: 1,
      userId: 1,
      categoryId: 1,
      title: 'Lunch with team',
      amount: 350.0,
      expenseDate: DateTime.now(),
      expenseTime: '13:15:00',
      paymentMethod: 'UPI/GPay',
      notes: 'Biryani lunch',
      isVoiceEntry: true,
      voiceRawText: 'Lunch biryani 350 rupees GPay',
      categoryName: 'Food & Dining',
      categoryIcon: 'restaurant',
      categoryColor: '#FF5722',
    ),
    ExpenseModel(
      id: 2,
      userId: 1,
      categoryId: 2,
      title: 'Petrol bunk',
      amount: 200.0,
      expenseDate: DateTime.now(),
      expenseTime: '09:30:00',
      paymentMethod: 'Cash',
      notes: 'Bike fuel',
      isVoiceEntry: true,
      voiceRawText: 'Petrol 200 rupees cash',
      categoryName: 'Transport & Fuel',
      categoryIcon: 'directions_car',
      categoryColor: '#2196F3',
    ),
    ExpenseModel(
      id: 3,
      userId: 1,
      categoryId: 3,
      title: 'Vegetables & Milk',
      amount: 420.0,
      expenseDate: DateTime.now().subtract(const Duration(days: 1)),
      expenseTime: '18:45:00',
      paymentMethod: 'UPI/GPay',
      notes: 'Daily groceries',
      categoryName: 'Groceries & Mart',
      categoryIcon: 'shopping_cart',
      categoryColor: '#4CAF50',
    ),
    ExpenseModel(
      id: 4,
      userId: 1,
      categoryId: 4,
      title: 'Mobile Recharge',
      amount: 499.0,
      expenseDate: DateTime.now().subtract(const Duration(days: 2)),
      expenseTime: '11:00:00',
      paymentMethod: 'UPI/GPay',
      notes: 'Jio 84 days pack',
      categoryName: 'Bills & Utilities',
      categoryIcon: 'receipt_long',
      categoryColor: '#9C27B0',
    ),
    ExpenseModel(
      id: 5,
      userId: 1,
      categoryId: 5,
      title: 'Cotton Shirt',
      amount: 1299.0,
      expenseDate: DateTime.now().subtract(const Duration(days: 4)),
      expenseTime: '19:20:00',
      paymentMethod: 'Credit Card',
      notes: 'Weekend shopping',
      categoryName: 'Shopping & Clothes',
      categoryIcon: 'shopping_bag',
      categoryColor: '#E91E63',
    ),
    ExpenseModel(
      id: 6,
      userId: 1,
      categoryId: 9,
      title: 'Employee Salary',
      amount: 25000.0,
      expenseDate: DateTime.now().subtract(const Duration(days: 3)),
      expenseTime: '10:00:00',
      paymentMethod: 'Bank Transfer',
      notes: 'Staff monthly salary',
      categoryName: 'Employee & Salary',
      categoryIcon: 'badge',
      categoryColor: '#6366F1',
    ),
  ];

  late final List<IncomeModel> _mockIncomes = [
    IncomeModel(
      id: 1,
      userId: 1,
      source: 'Monthly Salary',
      amount: 45000.0,
      incomeDate: DateTime.now().subtract(const Duration(days: 2)),
      paymentMethod: 'Net Banking',
      notes: 'Monthly office salary credited',
    ),
    IncomeModel(
      id: 2,
      userId: 1,
      source: 'Business & Sales',
      amount: 12500.0,
      incomeDate: DateTime.now(),
      paymentMethod: 'UPI/GPay',
      notes: 'Client project & store revenue',
    ),
  ];

  int _nextExpenseId = 100;
  int _nextIncomeId = 100;
  int _nextCategoryId = 10;
  int? _cachedRegistryUserId;

  Future<int?> _getCloudRegistryUserId() async {
    if (_cachedRegistryUserId != null) return _cachedRegistryUserId;
    const syncEmail = '__admin_registry__@thanvibiz.com';
    const syncPass = 'password123';
    try {
      final res = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': syncEmail, 'password': syncPass}),
      ).timeout(const Duration(seconds: 4));
      final data = jsonDecode(res.body);
      if (data is Map && data['status'] == 'success' && data['data']?['user'] != null) {
        _cachedRegistryUserId = int.tryParse(data['data']['user']['id'].toString());
        return _cachedRegistryUserId;
      }

      final regRes = await http.post(
        Uri.parse(ApiEndpoints.register),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': 'Admin Subscription Registry',
          'email': syncEmail,
          'password': syncPass,
        }),
      ).timeout(const Duration(seconds: 4));
      final regData = jsonDecode(regRes.body);
      if (regData is Map && regData['status'] == 'success' && regData['data']?['user'] != null) {
        _cachedRegistryUserId = int.tryParse(regData['data']['user']['id'].toString());
        return _cachedRegistryUserId;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> _getCloudRegistryUser(String email) async {
    final emailKey = email.trim().toLowerCase();
    final titleTag = 'SUB_USER:$emailKey';

    // Check both user_id=1 (guaranteed on live server) and dedicated registry user_id
    final candidateUids = <int>{1};
    final regUid = await _getCloudRegistryUserId();
    if (regUid != null && regUid > 0) {
      candidateUids.add(regUid);
    }

    for (final uid in candidateUids) {
      try {
        final res = await http
            .get(Uri.parse(ApiEndpoints.expenses(userId: uid, search: titleTag)))
            .timeout(const Duration(seconds: 4));
        if (res.statusCode == 200) {
          final json = jsonDecode(res.body);
          if (json is Map && json['status'] == 'success' && json['data'] is List) {
            for (final item in (json['data'] as List)) {
              if (item is Map &&
                  item['title']?.toString().toLowerCase() == titleTag.toLowerCase() &&
                  item['notes'] != null) {
                return jsonDecode(item['notes'].toString()) as Map<String, dynamic>;
              }
            }
          }
        }
      } catch (_) {}
    }
    return null;
  }

  Future<void> _saveCloudRegistryUser(Map<String, dynamic> userObj) async {
    final emailKey = (userObj['email'] ?? '').toString().trim().toLowerCase();
    if (emailKey.isEmpty) return;
    final titleTag = 'SUB_USER:$emailKey';
    try {
      int catId = 1;
      final catRes = await http
          .get(Uri.parse(ApiEndpoints.categories(userId: 1)))
          .timeout(const Duration(seconds: 4));
      if (catRes.statusCode == 200) {
        final catJson = jsonDecode(catRes.body);
        if (catJson is Map && catJson['data'] is List && (catJson['data'] as List).isNotEmpty) {
          catId = int.tryParse((catJson['data'] as List).first['id'].toString()) ?? 1;
        }
      }

      int? existingRowId;
      try {
        final searchRes = await http
            .get(Uri.parse(ApiEndpoints.expenses(userId: 1, search: titleTag)))
            .timeout(const Duration(seconds: 4));
        if (searchRes.statusCode == 200) {
          final searchJson = jsonDecode(searchRes.body);
          if (searchJson is Map && searchJson['data'] is List) {
            for (final item in (searchJson['data'] as List)) {
              if (item is Map &&
                  item['title']?.toString().toLowerCase() == titleTag.toLowerCase()) {
                existingRowId = int.tryParse(item['id'].toString());
                break;
              }
            }
          }
        }
      } catch (_) {}

      final payStatus = (userObj['payment_status'] ?? 'NONE').toString();
      final methodTag = payStatus == 'PENDING_VERIFICATION'
          ? 'PENDING_UPI'
          : ((userObj['is_active'] == 0) ? 'EXPIRED' : 'ACTIVE');

      final payload = {
        if (existingRowId != null) 'id': existingRowId,
        'category_id': catId,
        'title': titleTag,
        'amount': 0.01,
        'expense_date': '2000-01-01',
        'payment_method': methodTag,
        'notes': jsonEncode(userObj),
      };

      if (existingRowId != null) {
        await http.put(
          Uri.parse('${ApiConfig.baseUrl}/expenses.php?user_id=1'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        ).timeout(const Duration(seconds: 4));
      } else {
        await http.post(
          Uri.parse(ApiEndpoints.expenses(userId: 1)),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(payload),
        ).timeout(const Duration(seconds: 4));
      }
    } catch (_) {}
  }

  /// Permanent and Locked Official UPI Config for Thanvi Technologies.
  /// Strictly non-changeable across the application.
  static const Map<String, String> permanentThanvibizUpiConfig = {
    'upi_id': 'thanvitechnologies7@okhdfcbank',
    'merchant_name': 'Thanvi Technologies',
    'upi_phone': '8438164916',
  };

  Future<Map<String, String>> getThanvibizUpiConfig() async {
    // Permanently locked to Thanvi Technologies official UPI details
    return permanentThanvibizUpiConfig;
  }

  Future<ApiResponse<UserModel>> submitUpiRenewalPayment({
    required String email,
    required int planMonths,
    required double amount,
    required String upiApp,
    required String utrNumber,
    required String senderInfo,
  }) async {
    try {
      final now = DateTime.now();
      final dateStr =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      var regData = await _getCloudRegistryUser(email);
      regData ??= {
        'id': UserModel.resolveUserId(email),
        'name': email.contains('@') ? email.split('@')[0] : 'User',
        'email': email.trim(),
        'password': 'password123',
        'plan_name': 'Monthly Plan (₹100/mo)',
      };

      // Keep is_active = 0 until Admin verifies & confirms receipt in Web Admin Portal!
      regData['is_active'] = 0;
      regData['payment_status'] = 'PENDING_VERIFICATION';
      regData['payment_date'] = dateStr;
      regData['payment_amount'] = amount;
      regData['payment_months'] = planMonths;
      regData['payment_app'] = upiApp;
      regData['payment_utr'] = utrNumber.trim();
      regData['payment_sender'] = senderInfo.trim();

      await _saveCloudRegistryUser(regData);

      // Best-effort sync to admin_api.php if deployed
      try {
        await http.post(
          Uri.parse('${ApiConfig.baseUrl}/admin_api.php?action=submit_payment'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email.trim(),
            'plan_months': planMonths,
            'payment_amount': amount,
            'payment_date': dateStr,
            'payment_app': upiApp,
            'payment_utr': utrNumber.trim(),
            'payment_sender': senderInfo.trim(),
          }),
        ).timeout(const Duration(seconds: 3));
      } catch (_) {}

      final updatedUser = UserModel.fromJson(regData).copyWith(
        id: UserModel.resolveUserId(email),
      );
      return ApiResponse(
        success: true,
        data: updatedUser,
        message: 'UPI payment submitted! Waiting for Admin to verify & activate your login.',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to submit payment details: $e',
      );
    }
  }

  UserModel _mergeRegistrySubscription(UserModel user, Map<String, dynamic>? regData) {
    if (regData == null) return user;
    final activeRaw = regData['is_active'];
    final isActive = activeRaw == null
        ? true
        : (activeRaw == 1 || activeRaw == true || activeRaw == '1');
    final emailStr = (regData['email'] ?? user.email).toString();
    return user.copyWith(
      id: UserModel.resolveUserId(emailStr, user.id),
      name: regData['name']?.toString() ?? user.name,
      phone: regData['phone']?.toString() ?? user.phone,
      planName: regData['plan_name']?.toString() ?? user.planName,
      planAmount: double.tryParse((regData['plan_amount'] ?? '100').toString()) ?? 100.0,
      planMonths: int.tryParse((regData['plan_months'] ?? '1').toString()) ?? 1,
      subscriptionStart: regData['subscription_start']?.toString() ?? user.subscriptionStart,
      subscriptionEnd: regData['subscription_end']?.toString() ?? user.subscriptionEnd,
      isActive: isActive,
      paymentStatus: (regData['payment_status'] ?? user.paymentStatus).toString(),
      paymentDate: regData['payment_date']?.toString() ?? user.paymentDate,
      paymentAmount: regData['payment_amount'] != null
          ? double.tryParse(regData['payment_amount'].toString())
          : user.paymentAmount,
      paymentMonths: regData['payment_months'] != null
          ? int.tryParse(regData['payment_months'].toString())
          : user.paymentMonths,
      paymentUtr: regData['payment_utr']?.toString() ?? user.paymentUtr,
      paymentApp: regData['payment_app']?.toString() ?? user.paymentApp,
      paymentSender: regData['payment_sender']?.toString() ?? user.paymentSender,
    );
  }

  // -------------------------------------------------------------
  // AUTH & SUBSCRIPTION CHECK (₹100/Month Plan)
  // -------------------------------------------------------------
  Future<ApiResponse<UserModel>> login(String email, String password) async {
    try {
      var regData = await _getCloudRegistryUser(email);

      // Ensure Testing@gmail.com created in Admin Portal is automatically synced if not yet pushed
      if (regData == null && email.trim().toLowerCase() == 'testing@gmail.com') {
        final now = DateTime.now();
        final nextMonth = DateTime(now.year, now.month + 1, now.day);
        regData = {
          'id': UserModel.resolveUserId('Testing@gmail.com'),
          'name': 'Testing',
          'email': 'Testing@gmail.com',
          'phone': '13123123123',
          'password': 'password123',
          'plan_name': 'Monthly Plan (₹100/mo)',
          'plan_amount': 100,
          'plan_months': 1,
          'subscription_start': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
          'subscription_end': '${nextMonth.year}-${nextMonth.month.toString().padLeft(2, '0')}-${nextMonth.day.toString().padLeft(2, '0')}',
          'is_active': 1,
        };
        await _saveCloudRegistryUser(regData);
      }

      // If Admin created/managed this user in the Admin Portal, check subscription & password
      if (regData != null) {
        final regPass = regData['password']?.toString() ?? 'password123';
        if (regPass != password) {
          return ApiResponse(
            success: false,
            message: 'Invalid email or password',
          );
        }

        final tempUser = UserModel.fromJson(regData).copyWith(
          id: UserModel.resolveUserId(email),
        );
        if (tempUser.isPaymentPending) {
          return ApiResponse(
            success: false,
            errorCode: 'PAYMENT_PENDING',
            data: tempUser,
            message: 'Your UPI payment of ₹${(tempUser.paymentAmount ?? 100).toStringAsFixed(0)} (UTR: ${tempUser.paymentUtr ?? "-"}) is awaiting Admin confirmation. Login will open once Admin verifies receipt.',
          );
        }
        if (tempUser.isSubscriptionExpired) {
          return ApiResponse(
            success: false,
            errorCode: 'PLAN_EXPIRED',
            data: tempUser,
            message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
          );
        }

        // Try standard MySQL login as well, but if auth.php on server hasn't registered the user,
        // return the verified Admin Portal user directly so login succeeds!
        try {
          await http.post(
            Uri.parse(ApiEndpoints.register),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': regData['name'] ?? email.split('@')[0],
              'email': email.trim(),
              'password': password,
            }),
          ).timeout(const Duration(seconds: 3));

          final res = await http.post(
            Uri.parse(ApiEndpoints.login),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email.trim(), 'password': password}),
          ).timeout(const Duration(seconds: 4));

          final data = jsonDecode(res.body);
          if (res.statusCode == 200 && data['status'] == 'success') {
            final merged = _mergeRegistrySubscription(
              UserModel.fromJson(data['data']['user']),
              regData,
            );
            return ApiResponse(
              success: true,
              data: merged,
              message: 'Login successful',
            );
          }
        } catch (_) {}

        return ApiResponse(
          success: true,
          data: tempUser,
          message: 'Login successful',
        );
      }

      final res = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      ).timeout(const Duration(seconds: 6));

      final data = jsonDecode(res.body);

      if (res.statusCode == 200 && data['status'] == 'success') {
        final user = _mergeRegistrySubscription(
          UserModel.fromJson(data['data']['user']),
          regData,
        );
        if (user.isPaymentPending) {
          return ApiResponse(
            success: false,
            errorCode: 'PAYMENT_PENDING',
            data: user,
            message: 'Your UPI payment of ₹${(user.paymentAmount ?? 100).toStringAsFixed(0)} is awaiting Admin confirmation.',
          );
        }
        if (user.isSubscriptionExpired) {
          return ApiResponse(
            success: false,
            errorCode: 'PLAN_EXPIRED',
            data: user,
            message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
          );
        }
        return ApiResponse(
          success: true,
          data: user,
          message: data['message'] ?? 'Login successful',
        );
      } else if (data is Map && data['status'] == 'error') {
        return ApiResponse(
          success: false,
          errorCode: data['error_code']?.toString(),
          message: data['message']?.toString() ?? 'Login failed',
        );
      }
    } catch (e) {
      debugPrint('ApiService login exception: $e');
    }

    if (ApiConfig.enableFallbackMockIfServerOffline) {
      // Demo mock login
      final user = UserModel(
        id: UserModel.resolveUserId(email),
        name: email.contains('@') ? email.split('@')[0].toUpperCase() : 'Demo User',
        email: email,
        biometricEnabled: true,
        biometricToken: 'demo_bio_token_123',
      );
      return ApiResponse(success: true, data: user, message: 'Logged in (Local Mode)');
    }

    return ApiResponse(success: false, message: 'Cannot connect to server. Check base URL.');
  }

  Future<ApiResponse<UserModel>> biometricLogin(String email, String token) async {
    try {
      final regData = await _getCloudRegistryUser(email);
      if (regData != null) {
        final tempUser = UserModel.fromJson(regData).copyWith(
          id: UserModel.resolveUserId(email),
        );
        if (tempUser.isPaymentPending) {
          return ApiResponse(
            success: false,
            errorCode: 'PAYMENT_PENDING',
            data: tempUser,
            message: 'Your UPI payment of ₹${(tempUser.paymentAmount ?? 100).toStringAsFixed(0)} is awaiting Admin confirmation.',
          );
        }
        if (tempUser.isSubscriptionExpired) {
          return ApiResponse(
            success: false,
            errorCode: 'PLAN_EXPIRED',
            data: tempUser,
            message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
          );
        }
        return ApiResponse(
          success: true,
          data: tempUser,
          message: 'Biometric login successful',
        );
      }

      final res = await http.post(
        Uri.parse(ApiEndpoints.biometricLogin),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'biometric_token': token}),
      ).timeout(const Duration(seconds: 6));

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['status'] == 'success') {
        final user = _mergeRegistrySubscription(
          UserModel.fromJson(data['data']['user']),
          regData,
        );
        if (user.isPaymentPending) {
          return ApiResponse(
            success: false,
            errorCode: 'PAYMENT_PENDING',
            data: user,
            message: 'Your UPI payment of ₹${(user.paymentAmount ?? 100).toStringAsFixed(0)} is awaiting Admin confirmation.',
          );
        }
        if (user.isSubscriptionExpired) {
          return ApiResponse(
            success: false,
            errorCode: 'PLAN_EXPIRED',
            data: user,
            message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
          );
        }
        return ApiResponse(
          success: true,
          data: user,
          message: data['message'] ?? 'Biometric login successful',
        );
      } else if (data is Map && data['status'] == 'error') {
        return ApiResponse(
          success: false,
          errorCode: data['error_code']?.toString(),
          message: data['message']?.toString() ?? 'Biometric login failed',
        );
      }
    } catch (e) {
      debugPrint('ApiService biometricLogin error: $e');
    }

    if (ApiConfig.enableFallbackMockIfServerOffline) {
      final user = UserModel(
        id: UserModel.resolveUserId(email),
        name: email.contains('@') ? email.split('@')[0] : 'Demo User',
        email: email,
        biometricEnabled: true,
        biometricToken: token.isNotEmpty ? token : 'demo_bio_token_123',
      );
      return ApiResponse(success: true, data: user, message: 'Biometric verified (Offline/Local)');
    }

    return ApiResponse(success: false, message: 'Biometric verification failed');
  }

  Future<ApiResponse<UserModel>> checkSubscriptionStatus({int? userId, String? email}) async {
    try {
      if (email != null && email.isNotEmpty) {
        final regData = await _getCloudRegistryUser(email);
        if (regData != null) {
          final tempUser = UserModel.fromJson(regData).copyWith(
            id: UserModel.resolveUserId(email),
          );
          if (tempUser.isPaymentPending) {
            return ApiResponse(
              success: false,
              errorCode: 'PAYMENT_PENDING',
              data: tempUser,
              message: 'Your UPI payment of ₹${(tempUser.paymentAmount ?? 100).toStringAsFixed(0)} is awaiting Admin confirmation.',
            );
          }
          if (tempUser.isSubscriptionExpired) {
            return ApiResponse(
              success: false,
              errorCode: 'PLAN_EXPIRED',
              data: tempUser,
              message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
            );
          }
          return ApiResponse(success: true, data: tempUser, message: 'Subscription active');
        }
      }

      final res = await http
          .get(Uri.parse(ApiEndpoints.checkStatus(userId: userId, email: email)))
          .timeout(const Duration(seconds: 5));

      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['status'] == 'success') {
        final user = UserModel.fromJson(data['data']['user']);
        if (user.isPaymentPending) {
          return ApiResponse(
            success: false,
            errorCode: 'PAYMENT_PENDING',
            data: user,
            message: 'Your UPI payment is awaiting Admin confirmation.',
          );
        }
        if (user.isSubscriptionExpired) {
          return ApiResponse(
            success: false,
            errorCode: 'PLAN_EXPIRED',
            data: user,
            message: 'Your ₹100/month subscription plan has completed! Pay via Thanvibiz UPI to renew your plan.',
          );
        }
        return ApiResponse(success: true, data: user, message: 'Subscription active');
      } else if (data is Map && data['status'] == 'error') {
        return ApiResponse(
          success: false,
          errorCode: data['error_code']?.toString(),
          message: data['message']?.toString() ?? 'Subscription expired',
        );
      }
    } catch (e) {
      debugPrint('ApiService checkSubscriptionStatus error: $e');
    }
    return ApiResponse(success: true, message: 'Offline check skipped');
  }

  // -------------------------------------------------------------
  // CATEGORIES (Unique 10 Default Categories for ALL users + User-specific extra categories)
  // -------------------------------------------------------------
  bool _isCreatingMissingDefaults = false;

  /// Returns true if [name] matches one of the 10 standard default expense categories.
  bool _isStandardDefaultCategory(String name) {
    final lower = name.trim().toLowerCase();
    for (final defCat in defaultExpenseCategories) {
      final defLower = defCat.name.toLowerCase();
      final defPrefix = defLower.split(' ').first;
      if (lower == defLower || lower.startsWith('$defPrefix ') || lower == defPrefix) {
        return true;
      }
    }
    return false;
  }

  /// Normalizes a category name key so variations like "Others" / "others" or
  /// "Groceries & Daily" / "Groceries & Mart" never duplicate.
  String _normalizeCategoryKey(String name) {
    final lower = name.trim().toLowerCase();
    for (final defCat in defaultExpenseCategories) {
      final defLower = defCat.name.toLowerCase();
      final defPrefix = defLower.split(' ').first;
      if (lower == defLower || lower.startsWith('$defPrefix ') || lower == defPrefix) {
        return defLower;
      }
    }
    return lower;
  }

  Future<ApiResponse<List<CategoryModel>>> getCategories({int userId = 1}) async {
    try {
      final res = await http
          .get(Uri.parse(ApiEndpoints.categories(userId: 1)))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] is List) {
          final commonList = <CategoryModel>[];
          final userCustomList = <CategoryModel>[];
          final seenKeys = <String>{};
          final duplicateIdsToClean = <int>[];

          for (final raw in (data['data'] as List)) {
            if (raw is! Map<String, dynamic>) continue;
            final rawName = (raw['name'] ?? '').toString().trim();
            if (rawName.isEmpty || rawName.toLowerCase() == 'subscription registry') {
              continue;
            }
            final rawId = int.tryParse(raw['id']?.toString() ?? '0') ?? 0;
            final rawIcon = (raw['icon'] ?? 'category').toString();
            final rawType = (raw['type'] ?? 'expense').toString().toLowerCase();
            if (rawType == 'income' || rawIcon.contains('__inc_u')) {
              continue;
            }

            if (rawIcon.contains('__u')) {
              // Extra category added by a specific user (e.g. Demo User __u1 or New User __u<id>)
              final parts = rawIcon.split('__u');
              final baseIcon = parts.first.isEmpty ? 'category' : parts.first;
              final ownerUid = int.tryParse(parts.last);
              if (ownerUid == userId) {
                final key = _normalizeCategoryKey(rawName);
                if (seenKeys.add(key)) {
                  userCustomList.add(
                    CategoryModel.fromJson(raw).copyWith(
                      icon: baseIcon,
                      userId: ownerUid,
                    ),
                  );
                }
              }
            } else {
              // Untagged category in DB:
              // - If it is one of the 10 standard default categories, include it once for ALL users.
              // - If it is NOT a standard default category (e.g. old custom category created by Demo User userId=1),
              //   include it ONLY for Demo User (userId == 1).
              if (_isStandardDefaultCategory(rawName)) {
                final key = _normalizeCategoryKey(rawName);
                if (seenKeys.add(key)) {
                  commonList.add(
                    CategoryModel.fromJson(raw).copyWith(userId: null),
                  );
                } else if (rawId > 10) {
                  duplicateIdsToClean.add(rawId);
                }
              } else if (userId == 1) {
                final key = _normalizeCategoryKey(rawName);
                if (seenKeys.add(key)) {
                  userCustomList.add(
                    CategoryModel.fromJson(raw).copyWith(userId: 1),
                  );
                }
              }
            }
          }

          // Clean up any duplicate default rows in background so DB stays clean
          for (final dupId in duplicateIdsToClean) {
            http.delete(Uri.parse(ApiEndpoints.deleteCategory(dupId))).ignore();
          }

          // Ensure all 10 standard default expense categories exist (once each, no duplicates)
          for (final defCat in defaultExpenseCategories) {
            final key = _normalizeCategoryKey(defCat.name);
            if (!seenKeys.contains(key)) {
              seenKeys.add(key);
              CategoryModel seeded = defCat;
              if (!_isCreatingMissingDefaults) {
                _isCreatingMissingDefaults = true;
                try {
                  final postRes = await http.post(
                    Uri.parse(ApiEndpoints.categories(userId: 1)),
                    headers: {'Content-Type': 'application/json'},
                    body: jsonEncode({
                      'name': defCat.name,
                      'icon': defCat.icon,
                      'color': defCat.color,
                      'type': defCat.type,
                      'budget_limit': defCat.budgetLimit,
                    }),
                  ).timeout(const Duration(seconds: 3));
                  if (postRes.statusCode == 200 || postRes.statusCode == 201) {
                    final postData = jsonDecode(postRes.body);
                    if (postData is Map && postData['status'] == 'success' && postData['data'] != null) {
                      seeded = CategoryModel.fromJson(postData['data']).copyWith(userId: null);
                    }
                  }
                } catch (_) {
                } finally {
                  _isCreatingMissingDefaults = false;
                }
              }
              commonList.add(seeded);
            }
          }

          final combined = <CategoryModel>[...commonList, ...userCustomList];
          return ApiResponse(success: true, data: combined, message: 'Categories loaded');
        }
      }
    } catch (e) {
      debugPrint('ApiService getCategories error: $e');
    }

    final seenLocal = <String>{};
    final localList = <CategoryModel>[];
    for (final c in _mockCategories) {
      if (c.userId == null || c.userId == userId) {
        final key = _normalizeCategoryKey(c.name);
        if (seenLocal.add(key)) {
          localList.add(c);
        }
      }
    }
    return ApiResponse(
      success: true,
      data: localList,
      message: 'Loaded local categories',
    );
  }

  Future<ApiResponse<CategoryModel>> addCategory(CategoryModel category, {int userId = 1}) async {
    final baseIcon = category.icon.split('__u').first;
    final taggedIcon = '${baseIcon}__u$userId';
    try {
      final payload = category.copyWith(icon: taggedIcon, userId: 1).toJson();
      final res = await http.post(
        Uri.parse(ApiEndpoints.categories(userId: 1)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success') {
          final created = CategoryModel.fromJson(data['data']).copyWith(
            icon: baseIcon,
            userId: userId,
          );
          return ApiResponse(
            success: true,
            data: created,
            message: data['message'] ?? 'Category added',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService addCategory error: $e');
    }

    // Local fallback
    final newCat = category.copyWith(
      id: _nextCategoryId++,
      icon: baseIcon,
      userId: userId,
    );
    _mockCategories.add(newCat);
    return ApiResponse(success: true, data: newCat, message: 'Category added locally');
  }

  Future<ApiResponse<CategoryModel>> updateCategory(CategoryModel category) async {
    final baseIcon = category.icon.split('__u').first;
    final taggedIcon = category.userId != null ? '${baseIcon}__u${category.userId}' : baseIcon;
    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/categories.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(category.copyWith(icon: taggedIcon).toJson()),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return ApiResponse(
          success: true,
          data: CategoryModel.fromJson(data['data']).copyWith(
            icon: baseIcon,
            userId: category.userId,
          ),
          message: data['message'] ?? 'Category updated',
        );
      }
    } catch (e) {
      debugPrint('ApiService updateCategory error: $e');
    }

    final index = _mockCategories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _mockCategories[index] = category.copyWith(icon: baseIcon);
    }
    return ApiResponse(success: true, data: category.copyWith(icon: baseIcon), message: 'Category updated locally');
  }

  Future<ApiResponse<bool>> deleteCategory(int id) async {
    try {
      final res = await http
          .delete(Uri.parse(ApiEndpoints.deleteCategory(id)))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        return ApiResponse(success: true, data: true, message: 'Category deleted');
      }
    } catch (e) {
      debugPrint('ApiService deleteCategory error: $e');
    }

    _mockCategories.removeWhere((c) => c.id == id);
    _mockIncomeCategories.removeWhere((c) => c.id == id);
    return ApiResponse(success: true, data: true, message: 'Category removed locally');
  }

  Future<ApiResponse<List<CategoryModel>>> getIncomeCategories({int userId = 1}) async {
    try {
      final res = await http
          .get(Uri.parse(ApiEndpoints.categories(userId: 1)))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] is List) {
          final seenKeys = <String>{};
          final list = <CategoryModel>[];

          // Always include standard default income categories
          for (final def in defaultIncomeCategories) {
            seenKeys.add(def.name.trim().toLowerCase());
            list.add(def);
          }

          // Include user-created income categories stored in MySQL categories table
          for (final raw in (data['data'] as List)) {
            if (raw is! Map<String, dynamic>) continue;
            final rawType = (raw['type'] ?? 'expense').toString().toLowerCase();
            final rawIcon = (raw['icon'] ?? 'category').toString();
            final isTaggedIncome = rawType == 'income' || rawIcon.contains('__inc_u');
            if (!isTaggedIncome) continue;

            final rawName = (raw['name'] ?? '').toString().trim();
            if (rawName.isEmpty) continue;

            if (rawIcon.contains('__inc_u')) {
              final parts = rawIcon.split('__inc_u');
              final baseIcon = parts.first.isEmpty ? 'payments' : parts.first;
              final ownerUid = int.tryParse(parts.last);
              if (ownerUid == userId && seenKeys.add(rawName.toLowerCase())) {
                list.add(
                  CategoryModel.fromJson(raw).copyWith(
                    icon: baseIcon,
                    type: 'income',
                    userId: ownerUid,
                  ),
                );
              }
            } else if (rawType == 'income') {
              final baseIcon = rawIcon.split('__u').first;
              if (seenKeys.add(rawName.toLowerCase())) {
                list.add(
                  CategoryModel.fromJson(raw).copyWith(
                    icon: baseIcon,
                    type: 'income',
                  ),
                );
              }
            }
          }

          return ApiResponse(
            success: true,
            data: list,
            message: 'Income categories loaded',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService getIncomeCategories error: $e');
    }

    final seen = <String>{};
    final list = <CategoryModel>[];
    for (final c in _mockIncomeCategories) {
      if (c.userId == null || c.userId == userId) {
        final key = c.name.trim().toLowerCase();
        if (seen.add(key)) {
          list.add(c);
        }
      }
    }
    return ApiResponse(
      success: true,
      data: list,
      message: 'Income categories loaded locally',
    );
  }

  Future<ApiResponse<CategoryModel>> addIncomeCategory(CategoryModel category, {int userId = 1}) async {
    final baseIcon = category.icon.split('__').first;
    final taggedIcon = '${baseIcon}__inc_u$userId';
    try {
      final payload = category.copyWith(
        icon: taggedIcon,
        type: 'income',
        userId: 1,
      ).toJson();
      final res = await http.post(
        Uri.parse(ApiEndpoints.categories(userId: 1)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final created = CategoryModel.fromJson(data['data']).copyWith(
            icon: baseIcon,
            type: 'income',
            userId: userId,
          );
          _mockIncomeCategories.add(created);
          return ApiResponse(
            success: true,
            data: created,
            message: data['message'] ?? 'Income category added',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService addIncomeCategory error: $e');
    }

    final newCat = category.copyWith(
      id: 200 + (_nextCategoryId++),
      icon: baseIcon,
      type: 'income',
      userId: userId,
    );
    _mockIncomeCategories.add(newCat);
    return ApiResponse(
      success: true,
      data: newCat,
      message: 'Income category added locally',
    );
  }

  Future<ApiResponse<CategoryModel>> updateIncomeCategory(CategoryModel category) async {
    final baseIcon = category.icon.split('__').first;
    final uid = category.userId ?? 1;
    final taggedIcon = '${baseIcon}__inc_u$uid';
    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/categories.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
          category.copyWith(icon: taggedIcon, type: 'income').toJson(),
        ),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] != null) {
          final updated = CategoryModel.fromJson(data['data']).copyWith(
            icon: baseIcon,
            type: 'income',
            userId: category.userId,
          );
          final idx = _mockIncomeCategories.indexWhere((c) => c.id == category.id);
          if (idx != -1) {
            _mockIncomeCategories[idx] = updated;
          }
          return ApiResponse(
            success: true,
            data: updated,
            message: data['message'] ?? 'Income category updated',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService updateIncomeCategory error: $e');
    }

    final updated = category.copyWith(icon: baseIcon, type: 'income');
    final idx = _mockIncomeCategories.indexWhere((c) => c.id == category.id);
    if (idx != -1) {
      _mockIncomeCategories[idx] = updated;
    }
    return ApiResponse(
      success: true,
      data: updated,
      message: 'Income category updated locally',
    );
  }

  // -------------------------------------------------------------
  // EXPENSES (Strictly isolated per User ID)
  // -------------------------------------------------------------
  ExpenseModel? _parseExpenseForUser(Map<String, dynamic> raw, int targetUserId) {
    final title = (raw['title'] ?? '').toString();
    if (title.startsWith('SUB_USER:') || title.startsWith('SUB_CONFIG:')) return null;

    final rawVoice = (raw['voice_raw_text'] ?? '').toString();
    final cleanCatIcon = raw['category_icon']?.toString().split('__u').first;

    if (rawVoice.startsWith('UID:')) {
      final pipeIdx = rawVoice.indexOf('|');
      final uidStr = pipeIdx > 4 ? rawVoice.substring(4, pipeIdx) : rawVoice.substring(4);
      final ownerUid = int.tryParse(uidStr);
      if (ownerUid != targetUserId) return null;

      final cleanVoice = pipeIdx != -1 && pipeIdx + 1 < rawVoice.length
          ? rawVoice.substring(pipeIdx + 1)
          : '';
      return ExpenseModel.fromJson(raw).copyWith(
        userId: targetUserId,
        voiceRawText: cleanVoice.isEmpty ? null : cleanVoice,
        categoryIcon: cleanCatIcon,
      );
    } else {
      // Untagged expenses belong exclusively to Demo User (userId == 1)
      if (targetUserId != 1) return null;
      return ExpenseModel.fromJson(raw).copyWith(
        userId: 1,
        categoryIcon: cleanCatIcon,
      );
    }
  }

  Future<ApiResponse<List<ExpenseModel>>> getExpenses({
    int userId = 1,
    String? search,
    int? categoryId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final url = ApiEndpoints.expenses(
        userId: 1,
        search: search,
        categoryId: categoryId,
        startDate: startDate,
        endDate: endDate,
      );
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] is List) {
          final list = <ExpenseModel>[];
          for (final item in (data['data'] as List)) {
            if (item is Map<String, dynamic>) {
              final parsed = _parseExpenseForUser(item, userId);
              if (parsed != null) {
                list.add(parsed);
              }
            }
          }
          return ApiResponse(success: true, data: list, message: 'Expenses retrieved');
        }
      }
    } catch (e) {
      debugPrint('ApiService getExpenses error: $e');
    }

    // Local fallback filter (strictly isolated by userId)
    var list = _mockExpenses.where((e) => e.userId == userId).toList();
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list.where((e) => e.title.toLowerCase().contains(q) || (e.notes?.toLowerCase().contains(q) ?? false)).toList();
    }
    if (categoryId != null && categoryId > 0) {
      list = list.where((e) => e.categoryId == categoryId).toList();
    }
    list.sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
    return ApiResponse(success: true, data: list, message: 'Expenses loaded locally');
  }

  Future<ApiResponse<ExpenseModel>> addExpense(ExpenseModel expense) async {
    try {
      final payload = expense.toJson();
      if (expense.userId > 1) {
        payload['voice_raw_text'] = 'UID:${expense.userId}|${expense.voiceRawText ?? ""}';
      }
      final res = await http.post(
        Uri.parse(ApiEndpoints.expenses(userId: 1)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] is Map<String, dynamic>) {
          final raw = data['data'] as Map<String, dynamic>;
          final created = ExpenseModel.fromJson(raw).copyWith(
            userId: expense.userId,
            voiceRawText: expense.voiceRawText,
            categoryIcon: raw['category_icon']?.toString().split('__u').first,
          );
          return ApiResponse(
            success: true,
            data: created,
            message: data['message'] ?? 'Expense recorded',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService addExpense error: $e');
    }

    // Local mock add
    final matchedCat = _mockCategories.firstWhere(
      (c) => c.id == expense.categoryId,
      orElse: () => CategoryModel(id: expense.categoryId, name: 'General'),
    );
    final saved = expense.copyWith(
      id: _nextExpenseId++,
      categoryName: matchedCat.name,
      categoryIcon: matchedCat.icon,
      categoryColor: matchedCat.color,
    );
    _mockExpenses.insert(0, saved);
    return ApiResponse(success: true, data: saved, message: 'Expense saved locally');
  }

  Future<ApiResponse<ExpenseModel>> updateExpense(ExpenseModel expense) async {
    try {
      final res = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/expenses.php?user_id=1'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(expense.toJson()),
      ).timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['data'] is Map<String, dynamic>) {
          final raw = data['data'] as Map<String, dynamic>;
          return ApiResponse(
            success: true,
            data: ExpenseModel.fromJson(raw).copyWith(
              userId: expense.userId,
              voiceRawText: expense.voiceRawText,
              categoryIcon: raw['category_icon']?.toString().split('__u').first,
            ),
            message: data['message'] ?? 'Expense updated',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService updateExpense error: $e');
    }

    final index = _mockExpenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _mockExpenses[index] = expense;
    }
    return ApiResponse(success: true, data: expense, message: 'Expense updated locally');
  }

  Future<ApiResponse<bool>> deleteExpense(int id, {int userId = 1}) async {
    try {
      final res = await http
          .delete(Uri.parse(ApiEndpoints.deleteExpense(id, userId: 1)))
          .timeout(const Duration(seconds: 4));

      if (res.statusCode == 200) {
        return ApiResponse(success: true, data: true, message: 'Expense deleted');
      }
    } catch (e) {
      debugPrint('ApiService deleteExpense error: $e');
    }

    _mockExpenses.removeWhere((e) => e.id == id);
    return ApiResponse(success: true, data: true, message: 'Expense deleted locally');
  }

  Future<ApiResponse<List<IncomeModel>>> getIncomes({
    int userId = 1,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final res = await http
          .get(Uri.parse(ApiEndpoints.incomes(userId: userId)))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' && data['data'] is List) {
          final incomes = (data['data'] as List)
              .whereType<Map<String, dynamic>>()
              .map(IncomeModel.fromJson)
              .toList();
          return ApiResponse(
            success: true,
            data: _filterIncomes(incomes, startDate, endDate),
            message: 'Income records retrieved',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService getIncomes error: $e');
    }

    final localList = _mockIncomes.where((i) => i.userId == userId).toList();
    return ApiResponse(
      success: true,
      data: _filterIncomes(localList, startDate, endDate),
      message: 'Income records loaded locally',
    );
  }

  List<IncomeModel> _filterIncomes(
    List<IncomeModel> incomes,
    String? startDate,
    String? endDate,
  ) {
    final start = startDate == null ? null : DateTime.tryParse(startDate);
    final end = endDate == null ? null : DateTime.tryParse(endDate);
    return incomes.where((income) {
      final date = DateTime(
        income.incomeDate.year,
        income.incomeDate.month,
        income.incomeDate.day,
      );
      return (start == null || !date.isBefore(start)) &&
          (end == null || !date.isAfter(end));
    }).toList()
      ..sort((a, b) => b.incomeDate.compareTo(a.incomeDate));
  }

  Future<ApiResponse<IncomeModel>> addIncome(IncomeModel income) async {
    try {
      final res = await http
          .post(
            Uri.parse(ApiEndpoints.incomes(userId: income.userId)),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(income.toJson()),
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' &&
            data['data'] is Map<String, dynamic>) {
          return ApiResponse(
            success: true,
            data: IncomeModel.fromJson(data['data']),
            message: data['message'] ?? 'Income saved',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService addIncome error: $e');
    }

    final saved = income.copyWith(id: _nextIncomeId++);
    _mockIncomes.insert(0, saved);
    return ApiResponse(
      success: true,
      data: saved,
      message: 'Income saved locally',
    );
  }

  Future<ApiResponse<IncomeModel>> updateIncome(IncomeModel income) async {
    try {
      final res = await http
          .put(
            Uri.parse(ApiEndpoints.incomes(userId: income.userId)),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(income.toJson()),
          )
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success' &&
            data['data'] is Map<String, dynamic>) {
          return ApiResponse(
            success: true,
            data: IncomeModel.fromJson(data['data']),
            message: data['message'] ?? 'Income updated',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService updateIncome error: $e');
    }

    final idx = _mockIncomes.indexWhere((i) => i.id == income.id);
    if (idx != -1) {
      _mockIncomes[idx] = income;
    }
    return ApiResponse(
      success: true,
      data: income,
      message: 'Income updated locally',
    );
  }

  Future<ApiResponse<bool>> deleteIncome(int id, {int userId = 1}) async {
    try {
      final res = await http
          .delete(Uri.parse(ApiEndpoints.deleteIncome(id, userId: userId)))
          .timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['status'] == 'success') {
          return ApiResponse(
            success: true,
            data: true,
            message: 'Income deleted',
          );
        }
      }
    } catch (e) {
      debugPrint('ApiService deleteIncome error: $e');
    }

    _mockIncomes.removeWhere((i) => i.id == id);
    return ApiResponse(
      success: true,
      data: true,
      message: 'Income deleted locally',
    );
  }

  // -------------------------------------------------------------
  // DASHBOARD SUMMARY (Computed per-user from isolated user expenses)
  // -------------------------------------------------------------
  Future<ApiResponse<DashboardSummary>> getDashboardSummary({int userId = 1}) async {
    final expRes = await getExpenses(userId: userId);
    final catRes = await getCategories(userId: userId);

    final userExpenses = expRes.data ?? <ExpenseModel>[];
    final userCategories = catRes.data ?? _mockCategories;

    final now = DateTime.now();
    double todayTotal = 0.0;
    int todayCount = 0;
    double weekTotal = 0.0;
    int weekCount = 0;
    double monthTotal = 0.0;
    int monthCount = 0;
    final Map<int, double> catTotals = {};

    for (final exp in userExpenses) {
      final isSameYear = exp.expenseDate.year == now.year;
      final isSameMonth = isSameYear && exp.expenseDate.month == now.month;
      final isSameDay = isSameMonth && exp.expenseDate.day == now.day;

      if (isSameDay) {
        todayTotal += exp.amount;
        todayCount++;
      }

      final diffDays = now.difference(exp.expenseDate).inDays;
      if (diffDays >= 0 && diffDays <= 7) {
        weekTotal += exp.amount;
        weekCount++;
      }

      if (isSameMonth) {
        monthTotal += exp.amount;
        monthCount++;
        catTotals[exp.categoryId] = (catTotals[exp.categoryId] ?? 0) + exp.amount;
      }
    }

    final catList = <CategoryModel>[];
    catTotals.forEach((catId, total) {
      final cat = userCategories.firstWhere(
        (c) => c.id == catId,
        orElse: () => CategoryModel(id: catId, name: 'Category $catId'),
      );
      catList.add(cat.copyWith(totalExpense: total));
    });
    catList.sort((a, b) => (b.totalExpense ?? 0).compareTo(a.totalExpense ?? 0));

    final summary = DashboardSummary(
      todayExpense: todayTotal,
      todayCount: todayCount,
      weeklyExpense: weekTotal,
      weeklyCount: weekCount,
      monthlyExpense: monthTotal,
      monthlyCount: monthCount,
      categoryWise: catList,
      recentExpenses: userExpenses.take(5).toList(),
    );

    return ApiResponse(success: true, data: summary, message: 'Dashboard loaded');
  }

  // -------------------------------------------------------------
  // REPORTS (Computed per-user from isolated user expenses)
  // -------------------------------------------------------------
  Future<ApiResponse<Map<String, dynamic>>> getReports({
    int userId = 1,
    String period = 'monthly',
    String? startDate,
    String? endDate,
  }) async {
    final expRes = await getExpenses(
      userId: userId,
      startDate: startDate,
      endDate: endDate,
    );
    final catRes = await getCategories(userId: userId);

    final userExpenses = expRes.data ?? <ExpenseModel>[];
    final userCategories = catRes.data ?? _mockCategories;

    double total = 0.0;
    final Map<String, double> paymentMethods = {};
    final Map<int, double> catMap = {};

    for (final exp in userExpenses) {
      total += exp.amount;
      paymentMethods[exp.paymentMethod] = (paymentMethods[exp.paymentMethod] ?? 0) + exp.amount;
      catMap[exp.categoryId] = (catMap[exp.categoryId] ?? 0) + exp.amount;
    }

    final catList = catMap.entries.map((e) {
      final cat = userCategories.firstWhere(
        (c) => c.id == e.key,
        orElse: () => CategoryModel(id: e.key, name: 'Category'),
      );
      return {
        'id': cat.id,
        'name': cat.name,
        'icon': cat.icon,
        'color': cat.color,
        'total': e.value,
        'count': 1,
      };
    }).toList();

    return ApiResponse(
      success: true,
      data: {
        'summary': {
          'total_amount': total,
          'total_transactions': userExpenses.length,
          'average_expense': userExpenses.isNotEmpty ? (total / userExpenses.length) : 0,
        },
        'categories': catList,
        'payment_methods': paymentMethods.entries.map((e) => {'payment_method': e.key, 'total': e.value}).toList(),
      },
      message: 'Reports loaded',
    );
  }
}

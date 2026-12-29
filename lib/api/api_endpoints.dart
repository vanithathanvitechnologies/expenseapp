import 'api_config.dart';

class ApiEndpoints {
  static String get login => '${ApiConfig.baseUrl}/auth.php?action=login';
  static String get biometricLogin => '${ApiConfig.baseUrl}/auth.php?action=biometric_login';
  static String get register => '${ApiConfig.baseUrl}/auth.php?action=register';
  static String get updateProfile => '${ApiConfig.baseUrl}/auth.php?action=update_profile';
  static String get sendOtp => '${ApiConfig.baseUrl}/otp.php?action=send_otp';
  static String get verifyOtp => '${ApiConfig.baseUrl}/otp.php?action=verify_otp';
  static String get razorpayConfig => '${ApiConfig.baseUrl}/razorpay.php?action=config';
  static String get razorpayCreateOrder => '${ApiConfig.baseUrl}/razorpay.php?action=create_order';
  static String get razorpayVerifyPayment => '${ApiConfig.baseUrl}/razorpay.php?action=verify_payment';
  static String checkStatus({int? userId, String? email}) {
    var url = '${ApiConfig.baseUrl}/auth.php?action=check_status';
    if (userId != null && userId > 0) url += '&user_id=$userId';
    if (email != null && email.isNotEmpty) url += '&email=${Uri.encodeComponent(email)}';
    return url;
  }

  static String categories({int userId = 1}) => '${ApiConfig.baseUrl}/categories.php?user_id=$userId';
  static String deleteCategory(int id) => '${ApiConfig.baseUrl}/categories.php?id=$id';

  static String expenses({
    int userId = 1,
    String? search,
    int? categoryId,
    String? startDate,
    String? endDate,
  }) {
    var url = '${ApiConfig.baseUrl}/expenses.php?user_id=$userId';
    if (search != null && search.isNotEmpty) url += '&search=${Uri.encodeComponent(search)}';
    if (categoryId != null && categoryId > 0) url += '&category_id=$categoryId';
    if (startDate != null && startDate.isNotEmpty) url += '&start_date=$startDate';
    if (endDate != null && endDate.isNotEmpty) url += '&end_date=$endDate';
    return url;
  }

  static String deleteExpense(int id, {int userId = 1}) =>
      '${ApiConfig.baseUrl}/expenses.php?id=$id&user_id=$userId';

  static String incomes({
    int userId = 1,
    String? startDate,
    String? endDate,
  }) {
    var url = '${ApiConfig.baseUrl}/incomes.php?user_id=$userId';
    if (startDate != null && startDate.isNotEmpty) {
      url += '&start_date=$startDate';
    }
    if (endDate != null && endDate.isNotEmpty) {
      url += '&end_date=$endDate';
    }
    return url;
  }

  static String deleteIncome(int id, {int userId = 1}) =>
      '${ApiConfig.baseUrl}/incomes.php?id=$id&user_id=$userId';

  static String dashboard({int userId = 1}) => '${ApiConfig.baseUrl}/dashboard.php?user_id=$userId';

  static String reports({
    int userId = 1,
    String period = 'monthly',
    String? startDate,
    String? endDate,
  }) {
    var url = '${ApiConfig.baseUrl}/reports.php?user_id=$userId&period=$period';
    if (startDate != null) url += '&start_date=$startDate';
    if (endDate != null) url += '&end_date=$endDate';
    return url;
  }
}

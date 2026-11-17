class ExpenseModel {
  final int id;
  final int userId;
  final int categoryId;
  final String title;
  final double amount;
  final DateTime expenseDate;
  final String? expenseTime;
  final String paymentMethod;
  final String? notes;
  final bool isVoiceEntry;
  final String? voiceRawText;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  ExpenseModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.title,
    required this.amount,
    required this.expenseDate,
    this.expenseTime,
    this.paymentMethod = 'Cash',
    this.notes,
    this.isVoiceEntry = false,
    this.voiceRawText,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['expense_date']?.toString() ?? DateTime.now().toIso8601String());
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return ExpenseModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id']?.toString() ?? '1') ?? 1,
      categoryId: int.tryParse(json['category_id']?.toString() ?? '1') ?? 1,
      title: json['title'] ?? 'Expense',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      expenseDate: parsedDate,
      expenseTime: json['expense_time'],
      paymentMethod: json['payment_method'] ?? 'Cash',
      notes: json['notes'],
      isVoiceEntry: json['is_voice_entry'] == 1 ||
          json['is_voice_entry'] == true ||
          json['is_voice_entry'] == '1',
      voiceRawText: json['voice_raw_text'],
      categoryName: json['category_name'],
      categoryIcon: json['category_icon'],
      categoryColor: json['category_color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'title': title,
      'amount': amount,
      'expense_date': "${expenseDate.year.toString().padLeft(4, '0')}-${expenseDate.month.toString().padLeft(2, '0')}-${expenseDate.day.toString().padLeft(2, '0')}",
      'expense_time': expenseTime,
      'payment_method': paymentMethod,
      'notes': notes,
      'is_voice_entry': isVoiceEntry ? 1 : 0,
      'voice_raw_text': voiceRawText,
    };
  }

  ExpenseModel copyWith({
    int? id,
    int? userId,
    int? categoryId,
    String? title,
    double? amount,
    DateTime? expenseDate,
    String? expenseTime,
    String? paymentMethod,
    String? notes,
    bool? isVoiceEntry,
    String? voiceRawText,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      expenseTime: expenseTime ?? this.expenseTime,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      isVoiceEntry: isVoiceEntry ?? this.isVoiceEntry,
      voiceRawText: voiceRawText ?? this.voiceRawText,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }
}

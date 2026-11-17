class IncomeModel {
  final int id;
  final int userId;
  final String source;
  final double amount;
  final DateTime incomeDate;
  final String? notes;
  final String paymentMethod;

  IncomeModel({
    required this.id,
    required this.userId,
    required this.source,
    required this.amount,
    required this.incomeDate,
    this.notes,
    this.paymentMethod = 'Cash',
  });

  factory IncomeModel.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(
        json['income_date']?.toString() ?? DateTime.now().toIso8601String(),
      );
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return IncomeModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      userId: int.tryParse(json['user_id']?.toString() ?? '1') ?? 1,
      source: json['source']?.toString() ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      incomeDate: parsedDate,
      notes: json['notes']?.toString(),
      paymentMethod: json['payment_method']?.toString() ?? 'Cash',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'source': source,
        'amount': amount,
        'income_date':
            '${incomeDate.year.toString().padLeft(4, '0')}-${incomeDate.month.toString().padLeft(2, '0')}-${incomeDate.day.toString().padLeft(2, '0')}',
        'notes': notes,
        'payment_method': paymentMethod,
      };

  IncomeModel copyWith({
    int? id,
    int? userId,
    String? source,
    double? amount,
    DateTime? incomeDate,
    String? notes,
    String? paymentMethod,
  }) {
    return IncomeModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      source: source ?? this.source,
      amount: amount ?? this.amount,
      incomeDate: incomeDate ?? this.incomeDate,
      notes: notes ?? this.notes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}

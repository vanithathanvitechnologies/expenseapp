class CategoryModel {
  final int id;
  final int? userId;
  final String name;
  final String icon;
  final String color;
  final String type; // 'expense' or 'income'
  final double budgetLimit;
  final double? totalExpense; // For dashboard & reports
  final int? transactionCount;

  CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    this.icon = 'category',
    this.color = '#2196F3',
    this.type = 'expense',
    this.budgetLimit = 0.0,
    this.totalExpense,
    this.transactionCount,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: json['user_id'] != null ? int.tryParse(json['user_id'].toString()) : null,
      name: json['name'] ?? 'General',
      icon: json['icon'] ?? 'category',
      color: json['color'] ?? '#2196F3',
      type: json['type'] ?? 'expense',
      budgetLimit: double.tryParse(json['budget_limit']?.toString() ?? '0') ?? 0.0,
      totalExpense: json['total'] != null ? double.tryParse(json['total'].toString()) : null,
      transactionCount: json['count'] != null ? int.tryParse(json['count'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'icon': icon,
      'color': color,
      'type': type,
      'budget_limit': budgetLimit,
    };
  }

  CategoryModel copyWith({
    int? id,
    int? userId,
    String? name,
    String? icon,
    String? color,
    String? type,
    double? budgetLimit,
    double? totalExpense,
    int? transactionCount,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      budgetLimit: budgetLimit ?? this.budgetLimit,
      totalExpense: totalExpense ?? this.totalExpense,
      transactionCount: transactionCount ?? this.transactionCount,
    );
  }
}

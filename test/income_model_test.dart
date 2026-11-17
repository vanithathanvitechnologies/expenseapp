import 'package:expenseapp/models/income_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('income JSON preserves source, amount, date, and optional details', () {
    final income = IncomeModel(
      id: 7,
      userId: 3,
      source: 'Salary',
      amount: 42500.50,
      incomeDate: DateTime(2026, 11, 12),
      notes: 'November salary',
      paymentMethod: 'UPI/GPay',
    );

    final decoded = IncomeModel.fromJson(income.toJson());

    expect(decoded.id, income.id);
    expect(decoded.userId, income.userId);
    expect(decoded.source, income.source);
    expect(decoded.amount, income.amount);
    expect(decoded.incomeDate, income.incomeDate);
    expect(decoded.notes, income.notes);
    expect(decoded.paymentMethod, income.paymentMethod);
  });
}

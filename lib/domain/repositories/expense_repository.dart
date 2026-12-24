import 'package:edu_connect/domain/entities/expense_entity.dart';

/// Contract for school operating-expense records.
abstract class ExpenseRepository {
  Future<List<ExpenseEntity>> getExpenses({required String schoolId});

  Future<ExpenseEntity> addExpense(ExpenseEntity expense);

  Future<ExpenseEntity> updateExpense(ExpenseEntity expense);

  Future<void> deleteExpense(String expenseId);
}

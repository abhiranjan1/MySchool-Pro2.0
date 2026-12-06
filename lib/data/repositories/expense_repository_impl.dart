import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';
import 'package:edu_connect/domain/repositories/expense_repository.dart';

/// Demo-mode expense repository. There is no production Firestore schema
/// for raw bookkeeping categories yet (see the note that used to sit above
/// the accountant "coming in next phase" placeholders), so — like
/// TransportRepositoryImpl's fuel/maintenance methods — this stays
/// in-memory only until a real backend for expense tracking is designed.
class ExpenseRepositoryImpl implements ExpenseRepository {
  @override
  Future<List<ExpenseEntity>> getExpenses({required String schoolId}) async {
    final results = MockData.expenses
        .where((e) => e.schoolId == schoolId)
        .toList();
    results.sort((a, b) => b.date.compareTo(a.date));
    return results;
  }

  @override
  Future<ExpenseEntity> addExpense(ExpenseEntity expense) async {
    MockData.expenses.add(expense);
    return expense;
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    MockData.expenses.removeWhere((e) => e.id == expenseId);
  }
}

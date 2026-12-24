import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final expenseListProvider =
    AsyncNotifierProvider<ExpenseListNotifier, List<ExpenseEntity>>(
      ExpenseListNotifier.new,
    );

class ExpenseListNotifier extends AsyncNotifier<List<ExpenseEntity>> {
  @override
  Future<List<ExpenseEntity>> build() => _fetch();

  Future<List<ExpenseEntity>> _fetch() async {
    final repo = ref.read(expenseRepositoryProvider);
    return repo.getExpenses(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addExpense(ExpenseEntity expense) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.addExpense(expense);
    await refresh();
  }

  Future<void> editExpense(ExpenseEntity expense) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.updateExpense(expense);
    await refresh();
  }

  Future<void> deleteExpense(String expenseId) async {
    final repo = ref.read(expenseRepositoryProvider);
    await repo.deleteExpense(expenseId);
    await refresh();
  }
}

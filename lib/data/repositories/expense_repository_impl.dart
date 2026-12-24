import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/expense_model.dart';
import 'package:edu_connect/domain/entities/expense_entity.dart';
import 'package:edu_connect/domain/repositories/expense_repository.dart';

/// Firestore-backed expense repository with demo-mode fallback.
class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.expenses);

  @override
  Future<List<ExpenseEntity>> getExpenses({required String schoolId}) async {
    if (_useDemoMode) {
      final results = MockData.expenses
          .where((e) => e.schoolId == schoolId)
          .toList();
      results.sort((a, b) => b.date.compareTo(a.date));
      return results;
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('date', descending: true)
        .get();
    return snapshot.docs.map(ExpenseModel.fromFirestore).toList();
  }

  @override
  Future<ExpenseEntity> addExpense(ExpenseEntity expense) async {
    if (_useDemoMode) {
      MockData.expenses.add(expense);
      return expense;
    }

    final model = ExpenseModel.fromEntity(expense);
    final docRef = expense.id.isEmpty
        ? _collection.doc()
        : _collection.doc(expense.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return ExpenseModel.fromFirestore(created);
  }

  @override
  Future<ExpenseEntity> updateExpense(ExpenseEntity expense) async {
    if (_useDemoMode) {
      final index = MockData.expenses.indexWhere((e) => e.id == expense.id);
      if (index == -1) throw StateError('Expense not found: ${expense.id}');
      MockData.expenses[index] = expense;
      return expense;
    }

    final model = ExpenseModel.fromEntity(expense);
    await _collection.doc(expense.id).update(model.toFirestore());
    final updated = await _collection.doc(expense.id).get();
    return ExpenseModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteExpense(String expenseId) async {
    if (_useDemoMode) {
      MockData.expenses.removeWhere((e) => e.id == expenseId);
      return;
    }
    await _collection.doc(expenseId).delete();
  }
}

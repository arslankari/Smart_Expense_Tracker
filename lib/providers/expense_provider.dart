import 'package:flutter/foundation.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<Expense> _expenses = [];
  int _nextId = 1;

  List<Expense> get expenses => List.unmodifiable(_expenses);

  // Add new expense. ID is assigned here.
  void addExpense({
    required String title,
    required double amount,
    required String category,
    required DateTime date,
  }) {
    final e = Expense(
      id: _nextId++,
      title: title,
      amount: amount,
      category: category,
      date: date,
    );
    _expenses.insert(0, e); // newest first
    notifyListeners();
  }

  // Update existing expense by id
  void updateExpense(Expense updated) {
    final idx = _expenses.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      _expenses[idx] = updated;
      notifyListeners();
    }
  }

  // Delete expense by id and return the deleted expense for undo
  Expense? deleteExpense(int id) {
    final idx = _expenses.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      final removed = _expenses.removeAt(idx);
      notifyListeners();
      return removed;
    }
    return null;
  }

  // restore an expense (used for undo)
  void restoreExpense(Expense expense) {
    _expenses.insert(0, expense);
    notifyListeners();
  }
}

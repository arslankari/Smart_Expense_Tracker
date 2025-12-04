import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/chart_widget.dart';
import 'add_expense_screen.dart';
import '../models/expense.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final expenses = provider.expenses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Expense Tracker'),
        backgroundColor: Colors.purple,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Chart card
            Card(
              child: SizedBox(
                width: double.infinity,
                height: 220,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ChartWidget(expenses: expenses),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Expenses',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.purple[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${expenses.length} items',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // List
            Expanded(
              child: expenses.isEmpty
                  ? const Center(
                      child: Text('No expenses added yet. Tap + to add one.'),
                    )
                  : ListView.builder(
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final e = expenses[index];
                        return Dismissible(
                          key: ValueKey(e.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            color: Colors.red,
                            child: const Icon(Icons.delete_forever, color: Colors.white),
                          ),
                          onDismissed: (_) {
                            final removed = provider.deleteExpense(e.id);
                            // show undo snackbar
                            if (removed != null) {
                              ScaffoldMessenger.of(context).clearSnackBars();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Deleted "${removed.title}"'),
                                  action: SnackBarAction(
                                    label: 'UNDO',
                                    onPressed: () {
                                      provider.restoreExpense(removed);
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          child: Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.purple[100],
                                child: Text(e.category.isNotEmpty ? e.category[0] : '?'),
                              ),
                              title: Text(e.title),
                              subtitle: Text(
                                '${e.category} • ${_formatDate(e.date)}',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Rs ${e.amount.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.purple,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.black54),
                                    onPressed: () async {
                                      // navigate to add/edit screen with the expense
                                      final updated = await Navigator.push<Expense?>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddExpenseScreen(editExpense: e),
                                        ),
                                      );
                                      // if updated is returned, provider will update it (handled in screen)
                                      if (updated != null) {
                                        // already handled in AddExpenseScreen via provider, but keep optional
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // open add screen
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}

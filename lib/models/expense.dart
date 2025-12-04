class Expense {
  final int id; // unique id assigned by provider
  String title;
  double amount;
  String category;
  DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  // useful for debugging/logging
  @override
  String toString() {
    return 'Expense(id:$id, title:$title, amount:$amount, category:$category, date:$date)';
  }
}

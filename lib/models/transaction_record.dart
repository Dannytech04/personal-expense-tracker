import 'package:material_ui/material_ui.dart';

class TransactionRecord {
  final int? id;
  final String title;
  final double amount;
  final bool isIncome;
  final String category;
  final DateTime date;

  const TransactionRecord({
    this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.category,
    required this.date,
  });

  TransactionRecord copyWith({
    int? id,
    String? title,
    double? amount,
    bool? isIncome,
    String? category,
    DateTime? date,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      isIncome: isIncome ?? this.isIncome,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  // Converts a TransactionRecord into a Map for SQLite storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': isIncome ? 'income' : 'expense',
      'category': category,
      'date': date.toIso8601String(),
    };
  }

  // Creates a TransactionRecord from a SQLite Map
  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    return TransactionRecord(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      isIncome: map['type'] == 'income',
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
    );
  }

  static const List<String> expenseCategories = [
    'Food',
    'Transport',
    'Education',
    'Shopping',
    'Bills',
    'Other Expenses',
  ];

  static const List<String> incomeCategories = [
    'Salary',
    'Other Income',
  ];

  static IconData getCategoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant_outlined;
      case 'Transport':
        return Icons.directions_bus_outlined;
      case 'Education':
        return Icons.menu_book_outlined;
      case 'Shopping':
        return Icons.shopping_bag_outlined;
      case 'Bills':
        return Icons.receipt_outlined;
      case 'Salary':
        return Icons.work_outline;
      case 'Other Income':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transport':
        return Colors.blue;
      case 'Education':
        return Colors.purple;
      case 'Shopping':
        return Colors.teal;
      case 'Bills':
        return Colors.red;
      case 'Salary':
        return Colors.green;
      case 'Other Income':
        return Colors.lightGreen;
      default:
        return Colors.blueGrey;
    }
  }
}
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/models/transaction_record.dart';
import 'package:personal_expense_tracker/services/transaction_manager.dart';
import 'package:personal_expense_tracker/utils/currency_helper.dart';

void main() {
  group('Financial Calculations & CRUD Tests', () {
    test('Calculates total income, total expenses, and current balance',
        () async {
      final manager = TransactionManager(useDatabase: false);

      await manager.addTransaction(
        TransactionRecord(
          title: 'Monthly Salary',
          amount: 250000.0,
          isIncome: true,
          category: 'Salary',
          date: DateTime(2026, 12, 1),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Groceries',
          amount: 35000.0,
          isIncome: false,
          category: 'Food',
          date: DateTime(2026, 12, 2),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Transport Fare',
          amount: 15000.0,
          isIncome: false,
          category: 'Transport',
          date: DateTime(2026, 12, 2),
        ),
      );

      expect(manager.totalIncome, 250000.0);
      expect(manager.totalExpenses, 50000.0);
      expect(manager.currentBalance, 200000.0);
    });

    test('Updates and deletes transactions accurately', () async {
      final manager = TransactionManager(useDatabase: false);

      await manager.addTransaction(
        TransactionRecord(
          title: 'Freelance Job',
          amount: 100000.0,
          isIncome: true,
          category: 'Other Income',
          date: DateTime(2026, 12, 1),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Internet Bill',
          amount: 20000.0,
          isIncome: false,
          category: 'Bills',
          date: DateTime(2026, 12, 2),
        ),
      );

      // Edit the expense from 20,000 to 25,000
      final expense = manager.allTransactions.firstWhere((t) => !t.isIncome);
      await manager.updateTransaction(expense.copyWith(amount: 25000.0));
      expect(manager.totalExpenses, 25000.0);
      expect(manager.currentBalance, 75000.0);

      // Delete the expense
      await manager.deleteTransaction(expense.id!);
      expect(manager.totalExpenses, 0.0);
      expect(manager.currentBalance, 100000.0);
    });
  });

  group('Validation & Filtering Tests', () {
    test('Rejects empty titles and zero, negative, or invalid amounts', () {
      expect(
        TransactionManager.validateInput(title: '   ', amountText: '500'),
        isNotNull,
      );
      expect(
        TransactionManager.validateInput(title: 'Lunch', amountText: '0'),
        isNotNull,
      );
      expect(
        TransactionManager.validateInput(title: 'Lunch', amountText: '-50'),
        isNotNull,
      );
      expect(
        TransactionManager.validateInput(title: 'Lunch', amountText: 'abc'),
        isNotNull,
      );
      expect(
        TransactionManager.validateInput(title: 'Lunch', amountText: '1500.50'),
        isNull,
      );
    });

    test('Filters transactions by All, Income, and Expense', () async {
      final manager = TransactionManager(useDatabase: false);

      await manager.addTransaction(
        TransactionRecord(
          title: 'Salary',
          amount: 100000.0,
          isIncome: true,
          category: 'Salary',
          date: DateTime(2026, 12, 1),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Books',
          amount: 12000.0,
          isIncome: false,
          category: 'Education',
          date: DateTime(2026, 12, 2),
        ),
      );

      expect(manager.filterTransactions('All').length, 2);
      expect(manager.filterTransactions('Income').length, 1);
      expect(manager.filterTransactions('Expense').length, 1);
    });
  });

  group('Monthly Analytics & Formatting Tests', () {
    test('Computes monthly totals and category breakdown correctly', () async {
      final manager = TransactionManager(useDatabase: false);

      await manager.addTransaction(
        TransactionRecord(
          title: 'December Pay',
          amount: 300000.0,
          isIncome: true,
          category: 'Salary',
          date: DateTime(2026, 12, 1),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Food A',
          amount: 20000.0,
          isIncome: false,
          category: 'Food',
          date: DateTime(2026, 12, 2),
        ),
      );
      await manager.addTransaction(
        TransactionRecord(
          title: 'Food B',
          amount: 10000.0,
          isIncome: false,
          category: 'Food',
          date: DateTime(2026, 12, 2),
        ),
      );

      expect(manager.getMonthlyIncome('December 2026'), 300000.0);
      expect(manager.getMonthlyExpenses('December 2026'), 30000.0);
      expect(manager.getMonthlyBalance('December 2026'), 270000.0);

      final breakdown = manager.getMonthlyCategoryBreakdown('December 2026');
      expect(breakdown['Food'], 30000.0);
    });

    test('Formats currency symbols and serializes SQLite maps properly', () {
      expect(
        CurrencyHelper.formatAmount(145000.5, 'NGN', showDecimals: true),
        '₦145,000.50',
      );
      expect(
        CurrencyHelper.formatAmount(145000.5, 'USD', showDecimals: false),
        '\$145,001',
      );

      final original = TransactionRecord(
        id: 7,
        title: 'Test Item',
        amount: 4500.0,
        isIncome: false,
        category: 'Shopping',
        date: DateTime(2026, 12, 2),
      );
      final restored = TransactionRecord.fromMap(original.toMap());
      expect(restored.id, 7);
      expect(restored.title, 'Test Item');
      expect(restored.amount, 4500.0);
      expect(restored.isIncome, false);
      expect(restored.category, 'Shopping');
    });
  });
}
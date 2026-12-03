import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_record.dart';
import '../utils/currency_helper.dart';
import 'database_helper.dart';

class TransactionManager extends ChangeNotifier {
  final bool useDatabase;

  TransactionManager({this.useDatabase = true});

  List<TransactionRecord> _transactions = [];
  int _memoryNextId = 1;

  bool _isLoading = true;
  String? _errorMessage;

  bool _isDarkMode = false;
  String _selectedCurrency = 'NGN';
  bool _confirmBeforeDelete = true;
  bool _showDecimals = true;

  // Loading & Error Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // App Preferences Getters
  bool get isDarkMode => _isDarkMode;
  String get selectedCurrency => _selectedCurrency;
  bool get confirmBeforeDelete => _confirmBeforeDelete;
  bool get showDecimals => _showDecimals;

  // Load saved preferences and SQLite transactions when the app opens
  Future<void> loadInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _selectedCurrency = prefs.getString('selectedCurrency') ?? 'NGN';
      _confirmBeforeDelete = prefs.getBool('confirmBeforeDelete') ?? true;
      _showDecimals = prefs.getBool('showDecimals') ?? true;

      if (useDatabase && !kIsWeb) {
        _transactions = await DatabaseHelper.instance.getAllTransactions();
      }
    } catch (e) {
      _errorMessage = 'Could not load saved records: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  Future<void> setCurrency(String code) async {
    _selectedCurrency = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedCurrency', code);
  }

  Future<void> setConfirmBeforeDelete(bool value) async {
    _confirmBeforeDelete = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('confirmBeforeDelete', value);
  }

  Future<void> setShowDecimals(bool value) async {
    _showDecimals = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('showDecimals', value);
  }

  // Sorted Transactions (Newest First)
  List<TransactionRecord> get allTransactions {
    final copy = List<TransactionRecord>.from(_transactions);
    copy.sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  List<TransactionRecord> get recentTransactions {
    final sorted = allTransactions;
    return sorted.take(5).toList();
  }

  List<TransactionRecord> filterTransactions(String filter) {
    final sorted = allTransactions;
    if (filter == 'Income') {
      return sorted.where((t) => t.isIncome).toList();
    } else if (filter == 'Expense') {
      return sorted.where((t) => !t.isIncome).toList();
    }
    return sorted;
  }

  // Core Financial Calculations
  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpenses {
    return _transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentBalance {
    return totalIncome - totalExpenses;
  }

  // Monthly Analytics Calculations
  List<String> get availableMonths {
    final Set<String> months = {
      CurrencyHelper.formatMonthYear(DateTime.now()),
    };
    for (final t in allTransactions) {
      months.add(CurrencyHelper.formatMonthYear(t.date));
    }
    return months.toList();
  }

  List<TransactionRecord> _transactionsForMonth(String monthYear) {
    return _transactions
        .where((t) => CurrencyHelper.formatMonthYear(t.date) == monthYear)
        .toList();
  }

  double getMonthlyIncome(String monthYear) {
    return _transactionsForMonth(monthYear)
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getMonthlyExpenses(String monthYear) {
    return _transactionsForMonth(monthYear)
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getMonthlyBalance(String monthYear) {
    return getMonthlyIncome(monthYear) - getMonthlyExpenses(monthYear);
  }

  Map<String, double> getMonthlyCategoryBreakdown(String monthYear) {
    final Map<String, double> totals = {};
    final monthlyExpenses =
        _transactionsForMonth(monthYear).where((t) => !t.isIncome);

    for (final t in monthlyExpenses) {
      totals[t.category] = (totals[t.category] ?? 0.0) + t.amount;
    }

    final sortedEntries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries);
  }

  // Input Validation Rule
  static String? validateInput({
    required String title,
    required String amountText,
  }) {
    if (title.trim().isEmpty) {
      return 'Description cannot be empty';
    }
    final double? parsed = double.tryParse(amountText.trim());
    if (parsed == null || parsed <= 0) {
      return 'Amount must be greater than 0';
    }
    return null;
  }

  // Create, Update, Delete Operations
  Future<void> addTransaction(TransactionRecord record) async {
    if (useDatabase && !kIsWeb) {
      final savedRecord =
          await DatabaseHelper.instance.insertTransaction(record);
      _transactions.add(savedRecord);
    } else {
      _transactions.add(record.copyWith(id: _memoryNextId++));
    }
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionRecord updatedRecord) async {
    if (useDatabase && !kIsWeb && updatedRecord.id != null) {
      await DatabaseHelper.instance.updateTransaction(updatedRecord);
    }
    final int index =
        _transactions.indexWhere((t) => t.id == updatedRecord.id);
    if (index != -1) {
      _transactions[index] = updatedRecord;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    if (useDatabase && !kIsWeb) {
      await DatabaseHelper.instance.deleteTransaction(id);
    }
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
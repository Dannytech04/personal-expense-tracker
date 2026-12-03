import 'package:material_ui/material_ui.dart';
import '../models/transaction_record.dart';
import '../services/transaction_manager.dart';
import '../utils/currency_helper.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionManager manager;
  final TransactionRecord? existingTransaction;

  const AddTransactionScreen({
    super.key,
    required this.manager,
    this.existingTransaction,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;

  late bool _isIncome;
  late DateTime _selectedDate;
  late String _selectedCategory;

  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    if (existing != null) {
      _titleController = TextEditingController(text: existing.title);
      _amountController = TextEditingController(
        text: existing.amount.toString(),
      );
      _isIncome = existing.isIncome;
      _selectedDate = existing.date;

      final validList = _isIncome
          ? TransactionRecord.incomeCategories
          : TransactionRecord.expenseCategories;
      _selectedCategory = validList.contains(existing.category)
          ? existing.category
          : validList.first;
    } else {
      _titleController = TextEditingController();
      _amountController = TextEditingController();
      _isIncome = false;
      _selectedDate = DateTime.now();
      _selectedCategory = TransactionRecord.expenseCategories.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final String cleanTitle = _titleController.text.trim();
    final double parsedAmount = double.parse(_amountController.text.trim());

    if (_isEditing) {
      final updatedRecord = widget.existingTransaction!.copyWith(
        title: cleanTitle,
        amount: parsedAmount,
        isIncome: _isIncome,
        category: _selectedCategory,
        date: _selectedDate,
      );
      widget.manager.updateTransaction(updatedRecord);
    } else {
      final newRecord = TransactionRecord(
        title: cleanTitle,
        amount: parsedAmount,
        isIncome: _isIncome,
        category: _selectedCategory,
        date: _selectedDate,
      );
      widget.manager.addTransaction(newRecord);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Updated "$cleanTitle"'
              : 'Saved "$cleanTitle"',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> currentCategories = _isIncome
        ? TransactionRecord.incomeCategories
        : TransactionRecord.expenseCategories;
    final String currencySymbol =
        CurrencyHelper.getSymbol(widget.manager.selectedCurrency);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('Expense'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('Income'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_isIncome},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _isIncome = newSelection.first;
                    _selectedCategory = _isIncome
                        ? TransactionRecord.incomeCategories.first
                        : TransactionRecord.expenseCategories.first;
                  });
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g., Lunch, Fuel, Client Payment',
                  prefixIcon: Icon(Icons.description_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount ($currencySymbol)',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.payments_outlined),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  return TransactionManager.validateInput(
                    title: 'valid',
                    amountText: value ?? '',
                  );
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                key: ValueKey(_isIncome),
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: currentCategories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _selectedCategory = newValue;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(4),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        CurrencyHelper.formatShortDate(_selectedDate),
                        style: const TextStyle(fontSize: 16),
                      ),
                      const Text(
                        'Change',
                        style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.check),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  child: Text(
                    _isEditing ? 'Update Transaction' : 'Save Transaction',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
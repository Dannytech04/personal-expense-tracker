import 'package:material_ui/material_ui.dart';
import '../models/transaction_record.dart';
import '../services/transaction_manager.dart';
import '../utils/currency_helper.dart';

class AnalyticsScreen extends StatefulWidget {
  final TransactionManager manager;

  const AnalyticsScreen({
    super.key,
    required this.manager,
  });

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = widget.manager.availableMonths.first;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> months = widget.manager.availableMonths;
    if (!months.contains(_selectedMonth)) {
      _selectedMonth = months.first;
    }

    final String currency = widget.manager.selectedCurrency;
    final bool showDecimals = widget.manager.showDecimals;

    final double income = widget.manager.getMonthlyIncome(_selectedMonth);
    final double expenses =
        widget.manager.getMonthlyExpenses(_selectedMonth);
    final double monthlyBalance =
        widget.manager.getMonthlyBalance(_selectedMonth);
    final Map<String, double> categoryBreakdown =
        widget.manager.getMonthlyCategoryBreakdown(_selectedMonth);

    final double maxAmount = income > expenses ? income : expenses;
    final double incomeRatio = maxAmount > 0 ? income / maxAmount : 0;
    final double expenseRatio = maxAmount > 0 ? expenses / maxAmount : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Spending Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Month Selector Card
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 6.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: Colors.teal,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Month:',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    DropdownButton<String>(
                      value: _selectedMonth,
                      underline: const SizedBox(),
                      items: months.map((String month) {
                        return DropdownMenuItem<String>(
                          value: month,
                          child: Text(
                            month,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _selectedMonth = newValue;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 2. Monthly Summary Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Summary',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Monthly Income'),
                        Text(
                          CurrencyHelper.formatAmount(
                            income,
                            currency,
                            showDecimals: showDecimals,
                            includeSign: true,
                            isIncome: true,
                          ),
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Monthly Expenses'),
                        Text(
                          CurrencyHelper.formatAmount(
                            expenses,
                            currency,
                            showDecimals: showDecimals,
                            includeSign: true,
                            isIncome: false,
                          ),
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Net Monthly Balance',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          CurrencyHelper.formatAmount(
                            monthlyBalance,
                            currency,
                            showDecimals: showDecimals,
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: monthlyBalance >= 0
                                ? Colors.teal
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 3. Income vs. Expenses Bar Chart
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Income vs. Expenses Chart',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 160,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildVerticalBar(
                            label: 'Income',
                            amount: income,
                            ratio: incomeRatio,
                            color: Colors.green,
                            currency: currency,
                            showDecimals: showDecimals,
                          ),
                          _buildVerticalBar(
                            label: 'Expenses',
                            amount: expenses,
                            ratio: expenseRatio,
                            color: Colors.red,
                            currency: currency,
                            showDecimals: showDecimals,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 4. Spending by Category Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spending by Category',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (categoryBreakdown.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.0),
                        child: Center(
                          child: Text(
                            'No expenses recorded for this month.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      ...categoryBreakdown.entries.map((entry) {
                        final String categoryName = entry.key;
                        final double amount = entry.value;
                        final Color color =
                            TransactionRecord.getCategoryColor(
                          categoryName,
                        );
                        final IconData icon =
                            TransactionRecord.getCategoryIcon(
                          categoryName,
                        );
                        final double percentage =
                            expenses > 0 ? (amount / expenses) : 0.0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(icon, size: 18, color: color),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      categoryName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${CurrencyHelper.formatAmount(amount, currency, showDecimals: showDecimals)} (${(percentage * 100).toStringAsFixed(1)}%)',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: percentage,
                                  minHeight: 10,
                                  backgroundColor:
                                      color.withValues(alpha: 0.15),
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(color),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalBar({
    required String label,
    required double amount,
    required double ratio,
    required Color color,
    required String currency,
    required bool showDecimals,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          CurrencyHelper.formatAmount(
            amount,
            currency,
            showDecimals: showDecimals,
          ),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 56,
          height: (96 * ratio).clamp(8.0, 96.0),
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
import 'package:material_ui/material_ui.dart';
import '../models/transaction_record.dart';
import '../utils/currency_helper.dart';

class TransactionTile extends StatelessWidget {
  final TransactionRecord transaction;
  final String currencyCode;
  final bool showDecimals;
  final VoidCallback? onTap;
  final Widget? trailingMenu;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.currencyCode,
    required this.showDecimals,
    this.onTap,
    this.trailingMenu,
  });

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        transaction.isIncome ? Colors.green : Colors.red;
    final IconData categoryIcon =
        TransactionRecord.getCategoryIcon(transaction.category);
    final String formattedAmount = CurrencyHelper.formatAmount(
      transaction.amount,
      currencyCode,
      showDecimals: showDecimals,
      includeSign: true,
      isIncome: transaction.isIncome,
    );
    final String formattedDate =
        CurrencyHelper.formatShortDate(transaction.date);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: statusColor.withValues(alpha: 0.15),
          child: Icon(categoryIcon, color: statusColor),
        ),
        title: Text(
          transaction.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('${transaction.category} • $formattedDate'),
        trailing: trailingMenu == null
            ? Text(
                formattedAmount,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: statusColor,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formattedAmount,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: statusColor,
                    ),
                  ),
                  trailingMenu!,
                ],
              ),
      ),
    );
  }
}
import 'package:material_ui/material_ui.dart';
import '../services/transaction_manager.dart';

class SettingsScreen extends StatelessWidget {
  final TransactionManager manager;

  const SettingsScreen({
    super.key,
    required this.manager,
  });

  final List<Map<String, String>> _currencies = const [
    {'code': 'NGN', 'symbol': '₦'},
    {'code': 'USD', 'symbol': '\$'},
    {'code': 'EUR', 'symbol': '€'},
    {'code': 'GBP', 'symbol': '£'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Appearance',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                manager.isDarkMode
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
              ),
              title: const Text('Dark Mode'),
              subtitle: Text(
                manager.isDarkMode
                    ? 'Dark theme is active'
                    : 'Light theme is active',
              ),
              value: manager.isDarkMode,
              onChanged: manager.setDarkMode,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Currency & Preferences',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.currency_exchange_outlined),
                  title: const Text('Display Currency'),
                  subtitle: const Text('Choose your default currency symbol'),
                  trailing: DropdownButton<String>(
                    value: manager.selectedCurrency,
                    underline: const SizedBox(),
                    items: _currencies.map((currency) {
                      return DropdownMenuItem<String>(
                        value: currency['code'],
                        child: Text(
                          '${currency['symbol']} ${currency['code']}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    }).toList(),
                    onChanged: (String? newCode) {
                      if (newCode != null) {
                        manager.setCurrency(newCode);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Currency changed to $newCode'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.delete_sweep_outlined),
                  title: const Text('Confirm Before Deleting'),
                  subtitle: const Text(
                    'Ask for confirmation before removing a record',
                  ),
                  value: manager.confirmBeforeDelete,
                  onChanged: manager.setConfirmBeforeDelete,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.pin_outlined),
                  title: const Text('Show Decimal Places'),
                  subtitle: const Text('Display cents/kobo (e.g., 1,500.00)'),
                  value: manager.showDecimals,
                  onChanged: manager.setShowDecimals,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'About',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.account_balance_wallet_outlined),
                  title: Text('Personal Expense Tracker'),
                  subtitle: Text('Version 1.0.0 • Offline Local Storage'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.shield_outlined),
                  title: Text('Privacy'),
                  subtitle: Text(
                    'All financial records stay privately on your device.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
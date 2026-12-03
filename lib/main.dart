import 'package:material_ui/material_ui.dart';
import 'services/transaction_manager.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PersonalExpenseTrackerApp());
}

class PersonalExpenseTrackerApp extends StatefulWidget {
  const PersonalExpenseTrackerApp({super.key});

  @override
  State<PersonalExpenseTrackerApp> createState() =>
      _PersonalExpenseTrackerAppState();
}

class _PersonalExpenseTrackerAppState extends State<PersonalExpenseTrackerApp> {
  final TransactionManager _manager = TransactionManager();

  @override
  void initState() {
    super.initState();
    _manager.loadInitialData();
  }

  @override
  void dispose() {
    _manager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _manager,
      builder: (context, _) {
        return MaterialApp(
          title: 'Personal Expense Tracker',
          debugShowCheckedModeBanner: false,
          themeMode:
              _manager.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (_manager.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_manager.errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 56,
                  color: Colors.red,
                ),
                const SizedBox(height: 12),
                Text(
                  _manager.errorMessage!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _manager.loadInitialData,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MainNavigationScreen(manager: _manager);
  }
}
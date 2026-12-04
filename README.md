# Personal Expense Tracker

An offline-first Android mobile application built with **Flutter** and **Dart** for recording daily income and expenses, monitoring account balances, and analyzing monthly spending habits.

---

## 1. Problem Statement
Everyday expenses often go untracked when individuals rely on memory or desktop spreadsheets that are inconvenient to update on the go. Many existing finance apps require account registration, bank linking, or constant internet access. Users need a fast, private, offline mobile tool to log cash flow immediately and see where their money goes.

## 2. Project Objectives
- Provide a clean, responsive Material 3 interface for logging income and expenses on Android devices.
- Calculate total income, total expenses, and current balance accurately in real time.
- Categorize transactions and summarize monthly spending patterns visually.
- Persist all financial records and user preferences locally on the device using SQLite and SharedPreferences.
- Verify core financial math and validation rules through automated unit tests.

## 3. Main Features
- **Transaction Management:** Add, edit, and delete income and expense records with description, amount, category, and date.
- **Input Validation:** Blocks empty descriptions and zero, negative, or non-numeric amounts with clear error prompts.
- **Live Financial Dashboard:** Displays Current Balance, Total Income, Total Expenses, and the 5 most recent transactions.
- **Searchable & Filterable History:** View all chronological transactions and filter by **All**, **Income**, or **Expense**, with optional delete confirmation dialogs.
- **8 Standard Categories:**
  - *Expenses:* Food, Transport, Education, Shopping, Bills, Other Expenses
  - *Income:* Salary, Other Income
- **Monthly Analytics:** Switch between active months to view net monthly balance, an Income vs. Expenses comparison bar chart, and category-by-category spending percentages.
- **Customization & Themes:** Switch between Light Mode and Dark Mode, choose display currency (`NGN`, `USD`, `EUR`, `GBP`), and toggle decimal formatting.

## 4. Technologies Used
- **Framework & Language:** Flutter (Material 3), Dart (Null Safety)
- **Local Database:** `sqflite` & `path` (SQLite relational storage)
- **Preferences Storage:** `shared_preferences`
- **State Management:** `ChangeNotifier` & `ListenableBuilder`
- **Testing:** `flutter_test` (Unit tests for financial calculations, validation, and serialization)

## 5. Application Screenshots
| Dashboard | Add Transaction | Transactions | Analytics |
| :---: | :---: | :---: | :---: |
| ![Dashboard](screenshots/dashboard.png) | ![Add Transaction](screenshots/add_transaction.png) | ![Transactions](screenshots/transactions.png) | ![Analytics](screenshots/analytics.png) |

## 6. Setup and Installation Instructions
1. **Prerequisites:** Install the Flutter SDK, Dart SDK, and Android SDK (via Android Studio or VS Code with the Flutter extension).
2. **Clone the repository:**
   ```bash
   git clone [https://github.com/YOUR_USERNAME/personal-expense-tracker.git](https://github.com/Dannytech04/personal-expense-tracker.git)
   cd personal-expense-tracker

## 7. Known Limitations & Future Improvements
- **Limitations:** Stores data locally on a single device; currency switcher changes the display symbol rather than converting historical amounts via live exchange rates.
- **Future Improvements:** Add CSV/PDF report exports, keyword search on the Transactions screen, and recurring bill reminders.

**[Download Android APK (v1.0.0)](https://github.com/Dannytech04/personal-expense-tracker/releases/latest)**

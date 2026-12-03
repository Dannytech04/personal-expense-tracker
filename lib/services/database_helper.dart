import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaction_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  Future<TransactionRecord> insertTransaction(
    TransactionRecord record,
  ) async {
    final db = await instance.database;
    final Map<String, dynamic> map = record.toMap()..remove('id');
    final int id = await db.insert(
      'transactions',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return record.copyWith(id: id);
  }

  Future<List<TransactionRecord>> getAllTransactions() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> rows = await db.query(
      'transactions',
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((row) => TransactionRecord.fromMap(row)).toList();
  }

  Future<int> updateTransaction(TransactionRecord record) async {
    final db = await instance.database;
    return await db.update(
      'transactions',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
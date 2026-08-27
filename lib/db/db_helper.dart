import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/customer.dart';
import '../models/gold_transaction.dart';
import '../models/personal_transaction.dart';
import '../models/transfer.dart';

/// لایه دسترسی به دیتابیس محلی (SQLite) — تمام داده‌ها فقط روی گوشی ذخیره می‌شوند.
class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'gold_ledger.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE personal_transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            type TEXT NOT NULL,
            category TEXT NOT NULL,
            amount REAL NOT NULL,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE customers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT,
            note TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE gold_transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customerId INTEGER NOT NULL,
            date TEXT NOT NULL,
            type TEXT NOT NULL,
            weightGrams REAL NOT NULL,
            pricePerGram REAL NOT NULL,
            paidAmount REAL NOT NULL DEFAULT 0,
            note TEXT,
            FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE transfers (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            fromCustomerId INTEGER NOT NULL,
            toCustomerId INTEGER NOT NULL,
            amount REAL NOT NULL,
            note TEXT,
            FOREIGN KEY (fromCustomerId) REFERENCES customers (id),
            FOREIGN KEY (toCustomerId) REFERENCES customers (id)
          )
        ''');
      },
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  // ---------------- حساب‌داری شخصی ----------------

  Future<int> insertPersonalTransaction(PersonalTransaction t) async {
    final db = await database;
    return db.insert('personal_transactions', t.toMap()..remove('id'));
  }

  Future<int> updatePersonalTransaction(PersonalTransaction t) async {
    final db = await database;
    return db.update('personal_transactions', t.toMap(),
        where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deletePersonalTransaction(int id) async {
    final db = await database;
    return db.delete('personal_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<PersonalTransaction>> getPersonalTransactions({
    DateTime? from,
    DateTime? to,
  }) async {
    final db = await database;
    String? where;
    List<Object?>? args;
    if (from != null && to != null) {
      where = 'date >= ? AND date < ?';
      args = [from.toIso8601String(), to.toIso8601String()];
    }
    final rows = await db.query(
      'personal_transactions',
      where: where,
      whereArgs: args,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => PersonalTransaction.fromMap(r)).toList();
  }

  // ---------------- مشتری‌ها ----------------

  Future<int> insertCustomer(Customer c) async {
    final db = await database;
    return db.insert('customers', c.toMap()..remove('id'));
  }

  Future<int> updateCustomer(Customer c) async {
    final db = await database;
    return db.update('customers', c.toMap(), where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> deleteCustomer(int id) async {
    final db = await database;
    return db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Customer>> getCustomers() async {
    final db = await database;
    final rows = await db.query('customers', orderBy: 'name ASC');
    return rows.map((r) => Customer.fromMap(r)).toList();
  }

  // ---------------- معاملات طلا ----------------

  Future<int> insertGoldTransaction(GoldTransaction t) async {
    final db = await database;
    return db.insert('gold_transactions', t.toMap()..remove('id'));
  }

  Future<int> updateGoldTransaction(GoldTransaction t) async {
    final db = await database;
    return db.update('gold_transactions', t.toMap(),
        where: 'id = ?', whereArgs: [t.id]);
  }

  Future<int> deleteGoldTransaction(int id) async {
    final db = await database;
    return db.delete('gold_transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<GoldTransaction>> getGoldTransactions({int? customerId}) async {
    final db = await database;
    final rows = await db.query(
      'gold_transactions',
      where: customerId != null ? 'customerId = ?' : null,
      whereArgs: customerId != null ? [customerId] : null,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => GoldTransaction.fromMap(r)).toList();
  }

  Future<List<GoldTransaction>> getAllGoldTransactions() => getGoldTransactions();

  // ---------------- حواله‌ها ----------------

  Future<int> insertTransfer(Transfer t) async {
    final db = await database;
    return db.insert('transfers', t.toMap()..remove('id'));
  }

  Future<int> deleteTransfer(int id) async {
    final db = await database;
    return db.delete('transfers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Transfer>> getTransfers({int? customerId}) async {
    final db = await database;
    final rows = await db.query(
      'transfers',
      where: customerId != null
          ? 'fromCustomerId = ? OR toCustomerId = ?'
          : null,
      whereArgs: customerId != null ? [customerId, customerId] : null,
      orderBy: 'date DESC, id DESC',
    );
    return rows.map((r) => Transfer.fromMap(r)).toList();
  }
}

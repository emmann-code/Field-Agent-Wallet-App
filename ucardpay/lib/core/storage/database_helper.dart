import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode, debugPrint;

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Web-only in-memory storage fallback
  static List<Map<String, dynamic>> _webCustomers = [];
  static List<Map<String, dynamic>> _webTransactions = [];
  static bool _webInitialized = false;

  DatabaseHelper._init();

  void _initWeb() {
    if (_webInitialized) return;
    _webInitialized = true;
    if (kDebugMode) {
      debugPrint('[DB] SQLite initialized successfully');
    }

    final now = DateTime.now();
    _webCustomers = [
      {
        'id': 'cust_1',
        'name': 'Ngozi Adeyemi',
        'phoneNumber': '0801 234 5678',
        'accountNumber': '0123456789',
        'createdAt': now.subtract(const Duration(days: 30)).toIso8601String(),
      },
      {
        'id': 'cust_2',
        'name': 'Chukwuemeka Obi',
        'phoneNumber': '0802 345 6789',
        'accountNumber': '0987654321',
        'createdAt': now.subtract(const Duration(days: 28)).toIso8601String(),
      },
      {
        'id': 'cust_3',
        'name': 'Fatima Bello',
        'phoneNumber': '0803 456 7890',
        'accountNumber': '0456789012',
        'createdAt': now.subtract(const Duration(days: 25)).toIso8601String(),
      },
      {
        'id': 'cust_4',
        'name': 'Emmanuel Ibe',
        'phoneNumber': '0804 567 8901',
        'accountNumber': '0567890123',
        'createdAt': now.subtract(const Duration(days: 20)).toIso8601String(),
      },
      {
        'id': 'cust_5',
        'name': 'Amaka Okafor',
        'phoneNumber': '0805 678 9012',
        'accountNumber': '0678901234',
        'createdAt': now.subtract(const Duration(days: 15)).toIso8601String(),
      },
      {
        'id': 'cust_6',
        'name': 'Yusuf Danjuma',
        'phoneNumber': '0806 789 0123',
        'accountNumber': '0789012345',
        'createdAt': now.subtract(const Duration(days: 10)).toIso8601String(),
      },
    ];

    _webTransactions = [
      {
        'id': 'txn_1',
        'customerId': 'cust_1',
        'amount': 25000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'notes': 'Market deposit',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_2',
        'customerId': 'cust_2',
        'amount': 10000.0,
        'transactionType': 'cashOut',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'notes': 'Cash withdrawal',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_3',
        'customerId': 'cust_3',
        'amount': 5000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'notes': 'Savings deposit',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_4',
        'customerId': 'cust_4',
        'amount': 20000.0,
        'transactionType': 'cashOut',
        'status': 'failed',
        'createdAt': now.subtract(const Duration(hours: 6)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 6)).toIso8601String(),
        'notes': 'Server timeout - retry required',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_5',
        'customerId': 'cust_5',
        'amount': 20000.0,
        'transactionType': 'cashOut',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        'notes': 'Business withdrawal',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_6',
        'customerId': 'cust_6',
        'amount': 12000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
        'notes': 'Agent deposit',
        'syncAttempts': 1,
      },
    ];
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fieldpay_wallet.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    if (kDebugMode) {
      debugPrint('[DB] SQLite initialized successfully');
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Create Customers table
    await db.execute('''
      CREATE TABLE customers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        accountNumber TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // 2. Create Transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        customerId TEXT NOT NULL,
        amount REAL NOT NULL,
        transactionType TEXT NOT NULL,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        notes TEXT,
        syncAttempts INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed mock customers
    final customers = [
      {
        'id': 'cust_1',
        'name': 'Ngozi Adeyemi',
        'phoneNumber': '0801 234 5678',
        'accountNumber': '0123456789',
        'createdAt': DateTime.now().subtract(const Duration(days: 30)).toIso8601String(),
      },
      {
        'id': 'cust_2',
        'name': 'Chukwuemeka Obi',
        'phoneNumber': '0802 345 6789',
        'accountNumber': '0987654321',
        'createdAt': DateTime.now().subtract(const Duration(days: 28)).toIso8601String(),
      },
      {
        'id': 'cust_3',
        'name': 'Fatima Bello',
        'phoneNumber': '0803 456 7890',
        'accountNumber': '0456789012',
        'createdAt': DateTime.now().subtract(const Duration(days: 25)).toIso8601String(),
      },
      {
        'id': 'cust_4',
        'name': 'Emmanuel Ibe',
        'phoneNumber': '0804 567 8901',
        'accountNumber': '0567890123',
        'createdAt': DateTime.now().subtract(const Duration(days: 20)).toIso8601String(),
      },
      {
        'id': 'cust_5',
        'name': 'Amaka Okafor',
        'phoneNumber': '0805 678 9012',
        'accountNumber': '0678901234',
        'createdAt': DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
      },
      {
        'id': 'cust_6',
        'name': 'Yusuf Danjuma',
        'phoneNumber': '0806 789 0123',
        'accountNumber': '0789012345',
        'createdAt': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
      },
    ];

    for (var cust in customers) {
      await db.insert('customers', cust);
    }

    // Seed mock initial transactions
    final now = DateTime.now();
    final mockTxns = [
      {
        'id': 'txn_1',
        'customerId': 'cust_1',
        'amount': 25000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'notes': 'Market deposit',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_2',
        'customerId': 'cust_2',
        'amount': 10000.0,
        'transactionType': 'cashOut',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'notes': 'Cash withdrawal',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_3',
        'customerId': 'cust_3',
        'amount': 5000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 5)).toIso8601String(),
        'notes': 'Savings deposit',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_4',
        'customerId': 'cust_4',
        'amount': 20000.0,
        'transactionType': 'cashOut',
        'status': 'failed',
        'createdAt': now.subtract(const Duration(hours: 6)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(hours: 6)).toIso8601String(),
        'notes': 'Server timeout - retry required',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_5',
        'customerId': 'cust_5',
        'amount': 20000.0,
        'transactionType': 'cashOut',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(days: 1)).toIso8601String(),
        'notes': 'Business withdrawal',
        'syncAttempts': 1,
      },
      {
        'id': 'txn_6',
        'customerId': 'cust_6',
        'amount': 12000.0,
        'transactionType': 'cashIn',
        'status': 'synced',
        'createdAt': now.subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
        'updatedAt': now.subtract(const Duration(days: 1, hours: 2)).toIso8601String(),
        'notes': 'Agent deposit',
        'syncAttempts': 1,
      },
    ];

    for (var txn in mockTxns) {
      await db.insert('transactions', txn);
    }
  }

  // === Customers CRUD ===
  Future<List<Map<String, dynamic>>> getCustomers() async {
    if (kDebugMode) {
      debugPrint('[DB] Fetching customers from local storage');
    }
    if (kIsWeb) {
      _initWeb();
      final list = List<Map<String, dynamic>>.from(_webCustomers);
      list.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
      return list;
    }
    final db = await database;
    return await db.query('customers', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getCustomerById(String id) async {
    if (kIsWeb) {
      _initWeb();
      try {
        return _webCustomers.firstWhere((cust) => cust['id'] == id);
      } catch (_) {
        return null;
      }
    }
    final db = await database;
    final res = await db.query('customers', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> insertCustomer(Map<String, dynamic> customer) async {
    if (kDebugMode) {
      debugPrint('[DB] Customer saved locally');
    }
    if (kIsWeb) {
      _initWeb();
      final Map<String, dynamic> mutableCustomer = Map<String, dynamic>.from(customer);
      if (mutableCustomer['id'] == null) {
        mutableCustomer['id'] = const Uuid().v4();
      }
      _webCustomers.removeWhere((cust) => cust['id'] == mutableCustomer['id']);
      _webCustomers.add(mutableCustomer);
      return 1;
    }
    final db = await database;
    return await db.insert('customers', customer, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // === Transactions CRUD ===
  Future<List<Map<String, dynamic>>> getTransactions() async {
    if (kDebugMode) {
      debugPrint('[DB] Fetching transactions from local storage');
    }
    if (kIsWeb) {
      _initWeb();
      final list = List<Map<String, dynamic>>.from(_webTransactions);
      list.sort((a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
      return list;
    }
    final db = await database;
    return await db.query('transactions', orderBy: 'createdAt DESC');
  }

  Future<List<Map<String, dynamic>>> getTransactionsForCustomer(String customerId) async {
    if (kIsWeb) {
      _initWeb();
      final list = _webTransactions.where((txn) => txn['customerId'] == customerId).toList();
      list.sort((a, b) => (b['createdAt'] ?? '').compareTo(a['createdAt'] ?? ''));
      return list;
    }
    final db = await database;
    return await db.query('transactions', where: 'customerId = ?', whereArgs: [customerId], orderBy: 'createdAt DESC');
  }

  Future<Map<String, dynamic>?> getTransactionById(String id) async {
    if (kIsWeb) {
      _initWeb();
      try {
        return _webTransactions.firstWhere((txn) => txn['id'] == id);
      } catch (_) {
        return null;
      }
    }
    final db = await database;
    final res = await db.query('transactions', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> insertTransaction(Map<String, dynamic> transaction) async {
    if (kDebugMode) {
      debugPrint('[DB] Transaction saved locally');
      final status = transaction['status'] ?? 'pending';
      String displayStatus = 'Pending';
      if (status == 'syncing') displayStatus = 'Syncing';
      else if (status == 'synced') displayStatus = 'Synced';
      else if (status == 'failed') displayStatus = 'Failed';
      debugPrint('[TRANSACTION] Status: $displayStatus');
    }
    if (kIsWeb) {
      _initWeb();
      final Map<String, dynamic> mutableTxn = Map<String, dynamic>.from(transaction);
      if (mutableTxn['id'] == null) {
        mutableTxn['id'] = const Uuid().v4();
      }
      _webTransactions.removeWhere((txn) => txn['id'] == mutableTxn['id']);
      _webTransactions.add(mutableTxn);
      return 1;
    }
    final db = await database;
    return await db.insert('transactions', transaction, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateTransactionStatus(String id, String status, {int? syncAttempts, String? notes}) async {
    if (kDebugMode) {
      String displayStatus = 'Pending';
      if (status == 'syncing') displayStatus = 'Syncing';
      else if (status == 'synced') displayStatus = 'Synced';
      else if (status == 'failed') displayStatus = 'Failed';
      debugPrint('[TRANSACTION] Status updated: $displayStatus');
    }
    if (kIsWeb) {
      _initWeb();
      for (int i = 0; i < _webTransactions.length; i++) {
        if (_webTransactions[i]['id'] == id) {
          final Map<String, dynamic> updated = Map<String, dynamic>.from(_webTransactions[i]);
          updated['status'] = status;
          updated['updatedAt'] = DateTime.now().toIso8601String();
          if (syncAttempts != null) {
            updated['syncAttempts'] = syncAttempts;
          }
          if (notes != null) {
            updated['notes'] = notes;
          }
          _webTransactions[i] = updated;
          return 1;
        }
      }
      return 0;
    }
    final db = await database;
    final Map<String, dynamic> values = {
      'status': status,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (syncAttempts != null) {
      values['syncAttempts'] = syncAttempts;
    }
    if (notes != null) {
      values['notes'] = notes;
    }
    return await db.update('transactions', values, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTransaction(String id) async {
    if (kIsWeb) {
      _initWeb();
      final initialLength = _webTransactions.length;
      _webTransactions.removeWhere((txn) => txn['id'] == id);
      return initialLength - _webTransactions.length;
    }
    final db = await database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    if (kDebugMode) {
      debugPrint('[DB] Local database cleared');
    }
    if (kIsWeb) {
      _webCustomers.clear();
      _webTransactions.clear();
      _webInitialized = false;
      _initWeb();
      return;
    }
    final db = await database;
    await db.execute('DROP TABLE IF EXISTS customers');
    await db.execute('DROP TABLE IF EXISTS transactions');
    await _createDB(db, 1);
  }
}

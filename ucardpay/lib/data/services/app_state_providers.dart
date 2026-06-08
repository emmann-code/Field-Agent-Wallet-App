import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ucardpay/data/services/mock_api_service.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/core/storage/database_helper.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

/// Opening float balance — ₦429,000 Naira
const double kOpeningFloat = 429000.0;

// ─── Agent ────────────────────────────────────────────────────────────────────

class AgentNotifier extends Notifier<Agent?> {
  @override
  Agent? build() {
    _restore();
    return null;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('agent_session');
    if (raw != null) {
      final a = Agent.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (a.isTokenValid) state = a;
    }
  }

  Future<bool> login(
    String emailOrId,
    String password,
    MockApiService api,
  ) async {
    if (kDebugMode) {
      debugPrint('[AUTH] Initiating login for agent: $emailOrId');
    }
    try {
      final agent = await api.loginAgent(emailOrId, password);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('agent_session', jsonEncode(agent.toJson()));
      state = agent;
      if (kDebugMode) {
        debugPrint('[AUTH] Login successful for: ${agent.name}');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[AUTH] Login failed: $e');
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    if (kDebugMode) {
      debugPrint('[AUTH] Logging out');
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('agent_session');
    state = null;
    if (kDebugMode) {
      debugPrint('[AUTH] Session cleared');
    }
  }
}

final agentProvider = NotifierProvider<AgentNotifier, Agent?>(
  AgentNotifier.new,
);

// ─── Customers ────────────────────────────────────────────────────────────────

class CustomerListNotifier extends Notifier<List<Customer>> {
  final _db = DatabaseHelper.instance;
  List<Customer> _all = [];

  @override
  List<Customer> build() {
    loadCustomers();
    return [];
  }

  Future<void> loadCustomers() async {
    if (kDebugMode) {
      debugPrint('[CUSTOMER] Loading customers');
    }
    final rows = await _db.getCustomers();
    _all = rows.map(Customer.fromMap).toList();
    state = _all;
    if (kDebugMode) {
      debugPrint('[CUSTOMER] Found ${_all.length} customers');
    }
  }

  void search(String query) {
    if (query.isEmpty) {
      state = _all;
      return;
    }
    final q = query.toLowerCase();
    state = _all
        .where(
          (c) =>
              c.name.toLowerCase().contains(q) ||
              c.accountNumber.contains(q) ||
              c.phoneNumber.contains(q),
        )
        .toList();
  }

  Future<void> addCustomer(
    String name,
    String phone,
    String accountNumber,
  ) async {
    if (kDebugMode) {
      debugPrint('[CUSTOMER] Creating customer');
    }
    final c = Customer(
      id: 'cust_${const Uuid().v4().substring(0, 8)}',
      name: name,
      phoneNumber: phone,
      accountNumber: accountNumber,
      createdAt: DateTime.now(),
    );
    await _db.insertCustomer(c.toMap());
    await loadCustomers();
  }
}

final customerListProvider =
    NotifierProvider<CustomerListNotifier, List<Customer>>(
      CustomerListNotifier.new,
    );

// ─── Transactions ─────────────────────────────────────────────────────────────

class TransactionListNotifier extends Notifier<List<LocalTransaction>> {
  final _db = DatabaseHelper.instance;

  @override
  List<LocalTransaction> build() {
    loadTransactions();
    return [];
  }

  Future<void> loadTransactions() async {
    final rows = await _db.getTransactions();
    state = rows.map(LocalTransaction.fromMap).toList();
  }

  Future<LocalTransaction> createTransaction({
    required String customerId,
    required double amount,
    required TransactionType type,
    required String notes,
    required bool isOnline,
    required MockApiService api,
  }) async {
    if (kDebugMode) {
      debugPrint('[TRANSACTION] Creating transaction');
    }
    final now = DateTime.now();
    final txn = LocalTransaction(
      id: 'txn_${const Uuid().v4().substring(0, 12)}',
      customerId: customerId,
      amount: amount,
      transactionType: type,
      status: TransactionStatus.pending,
      createdAt: now,
      updatedAt: now,
      notes: notes,
      syncAttempts: 0,
    );
    if (kDebugMode) {
      debugPrint('[TRANSACTION] UUID generated: ${txn.id}');
      final formattedAmount = '₦${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
      debugPrint('[TRANSACTION] Amount: $formattedAmount');
      debugPrint('[TRANSACTION] Type: ${type == TransactionType.cashIn ? 'Cash In' : 'Cash Out'}');
    }
    await _db.insertTransaction(txn.toMap());
    await loadTransactions();

    if (kDebugMode) {
      debugPrint('[NETWORK] Connectivity: ${isOnline ? "Online" : "Offline"}');
    }
    if (isOnline) {
      if (kDebugMode) {
        debugPrint('[SYNC] Starting synchronization');
      }
      _syncSingle(txn, api);
    } else {
      if (kDebugMode) {
        debugPrint('[SYNC] API sync skipped');
        debugPrint('[TRANSACTION] Queued for synchronization');
      }
    }
    return txn;
  }

  Future<void> _syncSingle(LocalTransaction txn, MockApiService api) async {
    if (kDebugMode) {
      debugPrint('[SYNC] Syncing transaction: ${txn.id}');
    }
    await _db.updateTransactionStatus(
      txn.id,
      'syncing',
      syncAttempts: txn.syncAttempts + 1,
    );
    await loadTransactions();
    try {
      final ok = await api.syncTransaction(txn, false);
      if (ok) {
        if (kDebugMode) {
          debugPrint('[SYNC] Transaction synced successfully');
        }
      } else {
        if (kDebugMode) {
          debugPrint('[SYNC] Transaction sync failed (soft failure)');
        }
      }
      await _db.updateTransactionStatus(txn.id, ok ? 'synced' : 'pending');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[SYNC] Transaction sync error: $e');
      }
      await _db.updateTransactionStatus(
        txn.id,
        'failed',
        notes: e.toString().replaceAll('Exception: ', ''),
      );
    }
    await loadTransactions();
  }
}

final transactionListProvider =
    NotifierProvider<TransactionListNotifier, List<LocalTransaction>>(
      TransactionListNotifier.new,
    );

// ─── Sync Queue ───────────────────────────────────────────────────────────────

class SyncQueueNotifier extends Notifier<bool> {
  final _db = DatabaseHelper.instance;

  @override
  bool build() {
    ref.listen<bool>(connectivityProvider, (prev, next) {
      if (kDebugMode) {
        debugPrint('[NETWORK] Connectivity: ${next ? "Online" : "Offline"}');
      }
      if (next && (prev == false || prev == null)) {
        if (kDebugMode) {
          debugPrint('[SYNC] Connectivity restored');
          debugPrint('[SYNC] Processing pending queue');
        }
        syncAll();
      }
    });
    return false;
  }

  Future<void> syncAll() async {
    if (state) return;
    state = true;
    final api = ref.read(mockApiProvider);
    final queue = ref
        .read(transactionListProvider)
        .where(
          (t) =>
              t.status == TransactionStatus.pending ||
              t.status == TransactionStatus.failed,
        )
        .toList();
    if (kDebugMode) {
      debugPrint('[SYNC] Starting synchronization');
      debugPrint('[SYNC] ${queue.length} pending transactions found');
    }
    for (final txn in queue) {
      await _syncItem(txn, api);
    }
    state = false;
    if (kDebugMode) {
      debugPrint('[SYNC] Queue synchronization completed');
    }
  }

  Future<void> syncOne(String id) async {
    final txns = ref.read(transactionListProvider);
    final idx = txns.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final api = ref.read(mockApiProvider);
    await _syncItem(txns[idx], api);
  }

  Future<void> _syncItem(LocalTransaction txn, MockApiService api) async {
    final isOffline = !ref.read(connectivityProvider);
    if (kDebugMode) {
      debugPrint('[SYNC] Syncing transaction: ${txn.id}');
    }
    await _db.updateTransactionStatus(
      txn.id,
      'syncing',
      syncAttempts: txn.syncAttempts + 1,
    );
    await ref.read(transactionListProvider.notifier).loadTransactions();
    try {
      final ok = await api.syncTransaction(txn, isOffline);
      if (ok) {
        if (kDebugMode) {
          debugPrint('[SYNC] Transaction synced successfully');
        }
      } else {
        if (kDebugMode) {
          debugPrint('[SYNC] Transaction sync failed (soft failure)');
        }
      }
      await _db.updateTransactionStatus(txn.id, ok ? 'synced' : 'pending');
    } catch (e) {
      if (kDebugMode) {
        if (isOffline) {
          debugPrint('[SYNC] API sync skipped');
          debugPrint('[TRANSACTION] Queued for synchronization');
        } else {
          debugPrint('[SYNC] Transaction sync error: $e');
        }
      }
      await _db.updateTransactionStatus(
        txn.id,
        'failed',
        notes: e.toString().replaceAll('Exception: ', ''),
      );
    }
    await ref.read(transactionListProvider.notifier).loadTransactions();
  }
}

final syncQueueProvider = NotifierProvider<SyncQueueNotifier, bool>(
  SyncQueueNotifier.new,
);

// ─── Navigation index ─────────────────────────────────────────────────────────

final navigationIndexProvider = StateProvider<int>((_) => 0);

// ─── Dashboard stats ──────────────────────────────────────────────────────────

final dashboardStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final txns = ref.watch(transactionListProvider);
  final now = DateTime.now();

  double totalIn = 0, totalOut = 0;
  int pendingCount = 0, inCount = 0, outCount = 0;

  for (final t in txns) {
    if (t.status == TransactionStatus.pending ||
        t.status == TransactionStatus.failed) {
      pendingCount++;
    }
    final today =
        t.createdAt.year == now.year &&
        t.createdAt.month == now.month &&
        t.createdAt.day == now.day;
    if (today) {
      if (t.isCashIn) {
        totalIn += t.amount;
        inCount++;
      } else {
        totalOut += t.amount;
        outCount++;
      }
    }
  }

  return {
    'balance': kOpeningFloat + totalIn - totalOut,
    'totalIn': totalIn,
    'totalOut': totalOut,
    'net': totalIn - totalOut,
    'pendingCount': pendingCount,
    'inCount': inCount,
    'outCount': outCount,
    'txCount': txns.length,
  };
});

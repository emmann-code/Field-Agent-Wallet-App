import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/core/storage/database_helper.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';
import 'package:ucardpay/data/services/mock_api_service.dart';

class SyncQueueScreen extends ConsumerStatefulWidget {
  const SyncQueueScreen({super.key});

  @override
  ConsumerState<SyncQueueScreen> createState() => _SyncQueueScreenState();
}

class _SyncQueueScreenState extends ConsumerState<SyncQueueScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );
  final Map<String, Customer> _customerCache = {};

  @override
  void initState() {
    super.initState();
    _loadAllCustomers();
  }

  Future<void> _loadAllCustomers() async {
    final list = await DatabaseHelper.instance.getCustomers();
    if (mounted) {
      setState(() {
        for (var map in list) {
          final cust = Customer.fromMap(map);
          _customerCache[cust.id] = cust;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final txns = ref.watch(transactionListProvider);
    final isSyncing = ref.watch(syncQueueProvider);
    final isOnline = ref.watch(connectivityProvider);

    // Filter to only pending and failed transactions
    final queue = txns
        .where(
          (t) =>
              t.status == TransactionStatus.pending ||
              t.status == TransactionStatus.failed ||
              t.status == TransactionStatus.syncing,
        )
        .toList();

    return Scaffold(
      backgroundColor: backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Sync Queue Manager',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          if (queue.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: TextButton.icon(
                  onPressed: isSyncing || !isOnline
                      ? null
                      : () => ref.read(syncQueueProvider.notifier).syncAll(),
                  icon: const Icon(Icons.sync_rounded, size: 16),
                  label: const Text(
                    'Retry All',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: purplePrimary,
                    disabledForegroundColor: Colors.grey.shade400,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Online status warning banner
              if (!isOnline)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wifi_off_rounded,
                        color: Colors.amber.shade800,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'You are currently OFFLINE. Syncing is suspended until internet connection is restored.',
                          style: TextStyle(
                            color: Colors.amber.shade900,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (isSyncing)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Synchronizing transactions with server... Please keep the app open.',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Queue description
              Text(
                'PENDING SYNC QUEUE (${queue.length} ITEMS)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.grey,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 12),

              // List of transactions
              Expanded(
                child: queue.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_done_rounded,
                              size: 64,
                              color: Colors.green.withOpacity(0.2),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Queue is completely clear!',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'All transactions have successfully synchronized with the central banking servers.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: queue.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          final txn = queue[index];
                          final isCashIn =
                              txn.transactionType == TransactionType.cashIn;
                          final cust = _customerCache[txn.customerId];
                          final isFailed =
                              txn.status == TransactionStatus.failed;
                          final isSyncingItem =
                              txn.status == TransactionStatus.syncing;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: isFailed
                                    ? Colors.red.withOpacity(0.2)
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color:
                                              (isCashIn
                                                      ? greenSecondary
                                                      : redTertiary)
                                                  .withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isCashIn
                                              ? Icons.arrow_downward_rounded
                                              : Icons.arrow_upward_rounded,
                                          color: isCashIn
                                              ? greenSecondary
                                              : redTertiary,
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              cust?.name ?? 'Loading Client...',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                color: black,
                                              ),
                                            ),
                                            Text(
                                              'Acc: ${cust?.accountNumber ?? "••••"} • Attempts: ${txn.syncAttempts}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.grey.shade500,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            _currencyFormat.format(txn.amount),
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w900,
                                              color: isCashIn
                                                  ? greenSecondary
                                                  : redTertiary,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          // Status indicator
                                          Text(
                                            txn.status.name.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              color: isFailed
                                                  ? Colors.red
                                                  : isSyncingItem
                                                  ? Colors.blue
                                                  : Colors.orange,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),

                                  // Error message display if failed
                                  if (isFailed && txn.notes.isNotEmpty) ...[
                                    const SizedBox(height: 10),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withOpacity(0.04),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Sync error: ${txn.notes}',
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],

                                  // Action Controls
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        'ID: ${txn.id.substring(0, 14)}...',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey.shade400,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                      const Spacer(),
                                      ElevatedButton(
                                        onPressed:
                                            !isOnline ||
                                                isSyncingItem ||
                                                isSyncing
                                            ? null
                                            : () => ref
                                                  .read(
                                                    syncQueueProvider.notifier,
                                                  )
                                                  .syncOne(txn.id),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: isFailed
                                              ? Colors.red
                                              : purplePrimary,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          isSyncingItem
                                              ? 'Syncing...'
                                              : 'Retry Sync',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

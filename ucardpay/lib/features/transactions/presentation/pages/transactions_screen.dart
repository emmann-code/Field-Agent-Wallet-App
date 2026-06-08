import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/core/storage/database_helper.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  final _fmtDate = DateFormat('dd MMM, h:mm a');
  final _fmt = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );
  final Map<String, Customer> _cache = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    _loadCustomers();
    Future.microtask(
      () => ref.read(transactionListProvider.notifier).loadTransactions(),
    );
  }

  Future<void> _loadCustomers() async {
    final rows = await DatabaseHelper.instance.getCustomers();
    if (mounted) {
      setState(() {
        for (final r in rows) {
          final c = Customer.fromMap(r);
          _cache[c.id] = c;
        }
      });
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<LocalTransaction> _filter(List<LocalTransaction> all) {
    if (_query.isEmpty) return all;
    final q = _query.toLowerCase();
    return all.where((t) {
      final c = _cache[t.customerId];
      return (c?.name.toLowerCase().contains(q) ?? false) ||
          (c?.accountNumber.contains(q) ?? false) ||
          t.id.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final txns = ref.watch(transactionListProvider);
    final filtered = _filter(txns);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('Transaction History'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(44),
          child: TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            labelColor: kPurpleDark,
            unselectedLabelColor: kText2,
            indicatorColor: kPurple,
            indicatorWeight: 3,
            labelStyle: const TextStyle(
              fontFamily: 'DM Sans',
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'DM Sans',
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
            tabs: const [
              Tab(text: 'All'),
              Tab(text: 'Money In'),
              Tab(text: 'Money Out'),
              Tab(text: 'Unsynced'),
              Tab(text: 'Synced'),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(
            children: [
              FPSearchField(
                controller: _searchCtrl,
                hint: 'Search by client name, account or reference…',
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _ListView(
                      list: filtered,
                      cache: _cache,
                      fmt: _fmt,
                      fmtDate: _fmtDate,
                    ),
                    _ListView(
                      list: filtered.where((t) => t.isCashIn).toList(),
                      cache: _cache,
                      fmt: _fmt,
                      fmtDate: _fmtDate,
                    ),
                    _ListView(
                      list: filtered.where((t) => !t.isCashIn).toList(),
                      cache: _cache,
                      fmt: _fmt,
                      fmtDate: _fmtDate,
                    ),
                    _ListView(
                      list: filtered
                          .where(
                            (t) =>
                                t.status == TransactionStatus.pending ||
                                t.status == TransactionStatus.failed,
                          )
                          .toList(),
                      cache: _cache,
                      fmt: _fmt,
                      fmtDate: _fmtDate,
                    ),
                    _ListView(
                      list: filtered
                          .where((t) => t.status == TransactionStatus.synced)
                          .toList(),
                      cache: _cache,
                      fmt: _fmt,
                      fmtDate: _fmtDate,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListView extends StatelessWidget {
  final List<LocalTransaction> list;
  final Map<String, Customer> cache;
  final NumberFormat fmt;
  final DateFormat fmtDate;

  const _ListView({
    required this.list,
    required this.cache,
    required this.fmt,
    required this.fmtDate,
  });

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 54,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 10),
            const Text(
              'No transactions here',
              style: TextStyle(
                fontSize: 14,
                color: kText2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (ctx, i) {
        final txn = list[i];
        final isIn = txn.isCashIn;
        final cust = cache[txn.customerId];
        return GestureDetector(
          onTap: () => ctx.push('/transaction-details', extra: txn),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                TxIconCircle(isCashIn: isIn),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cust?.name ?? 'Loading…',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: kText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        fmtDate.format(txn.createdAt),
                        style: const TextStyle(fontSize: 11, color: kText2),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${isIn ? '+' : '-'}${fmt.format(txn.amount)}',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isIn ? kTeal : kRed,
                      ),
                    ),
                    const SizedBox(height: 4),
                    StatusBadge(txn.status),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

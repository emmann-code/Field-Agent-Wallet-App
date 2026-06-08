import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/core/storage/database_helper.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';

class CustomerDetailsScreen extends ConsumerStatefulWidget {
  final Customer customer;
  const CustomerDetailsScreen({super.key, required this.customer});

  @override
  ConsumerState<CustomerDetailsScreen> createState() =>
      _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends ConsumerState<CustomerDetailsScreen> {
  final _fmt = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  @override
  Widget build(BuildContext context) {
    final c = widget.customer;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: _BackButton(),
        title: const Text('Client Details'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // ── Profile card ───────────────────────────────────────────
                  FPCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        CustomerAvatar(c.initials, radius: 32),
                        const SizedBox(height: 14),
                        Text(
                          c.name,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: kText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: kBorder),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _InfoPair(label: 'Account', value: c.accountNumber),
                            Container(width: 1, height: 32, color: kBorder),
                            _InfoPair(label: 'Phone', value: c.phoneNumber),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Transaction shortcuts ──────────────────────────────────
                  const SectionLabel('New Transaction'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/create-transaction',
                            extra: {
                              'customer': c,
                              'type': TransactionType.cashIn,
                            },
                          ),
                          icon: const Icon(
                            Icons.arrow_downward_rounded,
                            size: 18,
                          ),
                          label: const Text('Cash In'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kTeal,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Sora',
                              fontWeight: FontWeight.w700,
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/create-transaction',
                            extra: {
                              'customer': c,
                              'type': TransactionType.cashOut,
                            },
                          ),
                          icon: const Icon(
                            Icons.arrow_upward_rounded,
                            size: 18,
                          ),
                          label: const Text('Cash Out'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'Sora',
                              fontWeight: FontWeight.w700,
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── Transaction history ────────────────────────────────────
                  const SectionLabel('Transaction History'),
                  const SizedBox(height: 10),
                  FutureBuilder<List<Map<String, dynamic>>>(
                    future: DatabaseHelper.instance.getTransactionsForCustomer(
                      c.id,
                    ),
                    builder: (ctx, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(color: kPurple),
                          ),
                        );
                      }
                      if (!snap.hasData || snap.data!.isEmpty) {
                        return const _NoTxns();
                      }
                      final txns = snap.data!
                          .map(LocalTransaction.fromMap)
                          .toList();
                      return Column(
                        children: txns
                            .map((t) => _TxRow(txn: t, fmt: _fmt))
                            .toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 12),
    child: GestureDetector(
      onTap: () => context.pop(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kBorder),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: kText,
        ),
      ),
    ),
  );
}

class _InfoPair extends StatelessWidget {
  final String label;
  final String value;
  const _InfoPair({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: kText2,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
    ],
  );
}

class _NoTxns extends StatelessWidget {
  const _NoTxns();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Column(
      children: [
        Icon(
          Icons.receipt_long_outlined,
          size: 44,
          color: Colors.grey.shade300,
        ),
        const SizedBox(height: 8),
        const Text(
          'No transactions yet',
          style: TextStyle(fontSize: 13, color: kText2),
        ),
      ],
    ),
  );
}

class _TxRow extends StatelessWidget {
  final LocalTransaction txn;
  final NumberFormat fmt;
  const _TxRow({required this.txn, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final isIn = txn.isCashIn;
    return GestureDetector(
      onTap: () => context.push('/transaction-details', extra: txn),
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
                    isIn ? 'Cash In (Deposit)' : 'Cash Out (Withdrawal)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('dd MMM yyyy, h:mm a').format(txn.createdAt),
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
  }
}

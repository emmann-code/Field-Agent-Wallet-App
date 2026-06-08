import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/core/storage/database_helper.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class TransactionDetailsScreen extends ConsumerStatefulWidget {
  final LocalTransaction initialTransaction;

  const TransactionDetailsScreen({super.key, required this.initialTransaction});

  @override
  ConsumerState<TransactionDetailsScreen> createState() =>
      _TransactionDetailsScreenState();
}

class _TransactionDetailsScreenState
    extends ConsumerState<TransactionDetailsScreen> {
  Customer? _customer;
  final _fmt = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _loadCustomer();
  }

  Future<void> _loadCustomer() async {
    final map = await DatabaseHelper.instance.getCustomerById(
      widget.initialTransaction.customerId,
    );
    if (map != null && mounted)
      setState(() => _customer = Customer.fromMap(map));
  }

  void _shareReceipt() {
    showModalBottomSheet(
      context: context,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Share Receipt',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: kText,
              ),
            ),
            const SizedBox(height: 16),
            _ShareOption(
              icon: Icons.chat_bubble_rounded,
              label: 'WhatsApp',
              color: Color(0xFF25D366),
            ),
            _ShareOption(
              icon: Icons.picture_as_pdf_rounded,
              label: 'Download PDF',
              color: kRed,
            ),
            _ShareOption(
              icon: Icons.sms_rounded,
              label: 'Send via SMS',
              color: kPurple,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final txns = ref.watch(transactionListProvider);
    final idx = txns.indexWhere((t) => t.id == widget.initialTransaction.id);
    final txn = idx != -1 ? txns[idx] : widget.initialTransaction;
    final isIn = txn.isCashIn;
    final color = isIn ? kTeal : kRed;
    final isSyncing = ref.watch(syncQueueProvider);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(leading: _BackIcon(), title: const Text('Receipt')),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ── Receipt card ───────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: kBorder),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // colour top bar
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                      child: Column(
                        children: [
                          // icon
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isIn
                                  ? Icons.arrow_downward_rounded
                                  : Icons.arrow_upward_rounded,
                              color: color,
                              size: 28,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isIn
                                ? 'Cash In (Deposit)'
                                : 'Cash Out (Withdrawal)',
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: kText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat(
                              'dd MMM yyyy, h:mm a',
                            ).format(txn.createdAt),
                            style: const TextStyle(fontSize: 12, color: kText2),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _fmt.format(txn.amount),
                            style: TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              color: color,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // sync status
                          _SyncChip(status: txn.status),
                          const SizedBox(height: 22),
                          const Divider(color: kBorder),
                          const SizedBox(height: 14),

                          // ── Ref box ────────────────────────────────────
                          GestureDetector(
                            onTap: () {
                              Clipboard.setData(ClipboardData(text: txn.id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Reference copied!'),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: kPurpleLight,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'TRANSACTION REFERENCE',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: kPurpleDark,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          txn.id,
                                          style: const TextStyle(
                                            fontFamily: 'Sora',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: kPurpleDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(
                                    Icons.copy_rounded,
                                    color: kPurpleDark,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ── Detail rows ────────────────────────────────
                          _Row('Client Name', _customer?.name ?? '—'),
                          _Row(
                            'Account Number',
                            _customer?.accountNumber ?? '—',
                          ),
                          _Row('Phone Number', _customer?.phoneNumber ?? '—'),
                          _Row('Sync Attempts', txn.syncAttempts.toString()),
                          _Row('Note', txn.notes.isNotEmpty ? txn.notes : '—'),

                          if (txn.status == TransactionStatus.failed &&
                              txn.notes.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: kRedLight,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: kRed.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: kRed,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      txn.notes,
                                      style: const TextStyle(
                                        color: kRed,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Actions ────────────────────────────────────────────────
              if (txn.status == TransactionStatus.failed ||
                  txn.status == TransactionStatus.pending) ...[
                FPButton(
                  label: isSyncing ? 'Syncing…' : 'Retry Sync',
                  icon: Icons.sync_rounded,
                  onTap: isSyncing
                      ? null
                      : () => ref
                            .read(syncQueueProvider.notifier)
                            .syncOne(txn.id),
                ),
                const SizedBox(height: 10),
              ],
              FPButton(
                label: 'Share Receipt',
                icon: Icons.share_rounded,
                outlined: true,
                onTap: _shareReceipt,
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text(
                  'Back to Home',
                  style: TextStyle(
                    color: kText2,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _SyncChip extends StatelessWidget {
  final TransactionStatus status;
  const _SyncChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      TransactionStatus.synced => (kTealLight, Color(0xFF085041), '✓ Synced'),
      TransactionStatus.pending => (
        kAmberLight,
        Color(0xFF854F0B),
        '⏳ Pending Sync',
      ),
      TransactionStatus.syncing => (kPurpleLight, kPurpleDark, '↻ Syncing…'),
      TransactionStatus.failed => (
        kRedLight,
        Color(0xFF791F1F),
        '✕ Sync Failed',
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == TransactionStatus.syncing)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          else
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: kText2)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kText,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 22),
    ),
    title: Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: kText,
      ),
    ),
    onTap: () => Navigator.pop(context),
  );
}

class _BackIcon extends StatelessWidget {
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

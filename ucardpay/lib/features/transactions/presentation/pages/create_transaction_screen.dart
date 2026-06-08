import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';
import 'package:ucardpay/data/services/mock_api_service.dart';

class CreateTransactionScreen extends ConsumerStatefulWidget {
  final Customer customer;
  final TransactionType type;

  const CreateTransactionScreen({
    super.key,
    required this.customer,
    required this.type,
  });

  @override
  ConsumerState<CreateTransactionScreen> createState() =>
      _CreateTransactionScreenState();
}

class _CreateTransactionScreenState
    extends ConsumerState<CreateTransactionScreen> {
  String _amountStr = '';
  final _notesCtrl = TextEditingController();
  final _compactFmt = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 0,
  );

  bool get _isCashIn => widget.type == TransactionType.cashIn;
  Color get _color => _isCashIn ? kTeal : kRed;
  double get _amount => double.tryParse(_amountStr) ?? 0.0;

  void _press(String key) {
    setState(() {
      if (key == 'C') {
        _amountStr = '';
      } else if (key == '⌫') {
        if (_amountStr.isNotEmpty)
          _amountStr = _amountStr.substring(0, _amountStr.length - 1);
      } else if (_amountStr.length < 9) {
        _amountStr += key;
      }
    });
  }

  Future<void> _confirm() async {
    if (_amount <= 0) return;
    final isOnline = ref.read(connectivityProvider);
    final api = ref.read(mockApiProvider);
    final notes = _notesCtrl.text.trim().isEmpty
        ? (_isCashIn ? 'Cash deposit' : 'Cash withdrawal')
        : _notesCtrl.text.trim();

    // Show processing overlay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Material(color: Colors.transparent, child: _ProcessingCard()),
      ),
    );

    try {
      final txn = await ref
          .read(transactionListProvider.notifier)
          .createTransaction(
            customerId: widget.customer.id,
            amount: _amount,
            type: widget.type,
            notes: notes,
            isOnline: isOnline,
            api: api,
          );

      if (!mounted) return;
      Navigator.pop(context); // dismiss overlay
      context.replace('/transaction-details', extra: txn);
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // dismiss overlay
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating transaction: $e'),
          backgroundColor: kRed,
        ),
      );
    }
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: _BackIcon(),
        title: Text(_isCashIn ? 'New Cash In' : 'New Cash Out'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // ── Customer info ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: FPCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _isCashIn
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded,
                        color: _color,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.customer.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: kText,
                            ),
                          ),
                          Text(
                            'Acc: ${widget.customer.accountNumber}',
                            style: const TextStyle(fontSize: 12, color: kText2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Amount display ────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Text(
                      'ENTER AMOUNT',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: kText2,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _amountStr.isEmpty ? '₦0' : _compactFmt.format(_amount),
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        color: _amountStr.isEmpty ? kText2 : _color,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _notesCtrl,
                      decoration: InputDecoration(
                        hintText: 'Add a note (e.g. Market sales)…',
                        prefixIcon: const Icon(
                          Icons.notes_rounded,
                          color: kText2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),

            // ── Keypad + CTA ──────────────────────────────────────────────
            Container(
              color: kCard,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                children: [
                  _Keypad(onPress: _press),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 54,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _amount > 0 ? _confirm : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _color,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade200,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        _isCashIn ? 'Confirm Deposit' : 'Confirm Withdrawal',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Keypad ───────────────────────────────────────────────────────────────────

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onPress;
  const _Keypad({required this.onPress});

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['C', '0', '⌫'],
  ];

  @override
  Widget build(BuildContext context) => Column(
    children: _rows
        .map(
          (row) => Row(
            children: row
                .map(
                  (k) => Expanded(
                    child: _Key(label: k, onPress: onPress),
                  ),
                )
                .toList(),
          ),
        )
        .toList(),
  );
}

class _Key extends StatelessWidget {
  final String label;
  final ValueChanged<String> onPress;
  const _Key({required this.label, required this.onPress});

  @override
  Widget build(BuildContext context) {
    final isAction = label == 'C' || label == '⌫';
    return Padding(
      padding: const EdgeInsets.all(4),
      child: InkWell(
        onTap: () => onPress(label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isAction ? kBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isAction ? 18 : 22,
              fontWeight: FontWeight.w600,
              color: label == '⌫' ? kRed : kText,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Processing overlay ───────────────────────────────────────────────────────

class _ProcessingCard extends StatelessWidget {
  const _ProcessingCard();
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 48),
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(color: kPurple),
        SizedBox(height: 16),
        Text(
          'Securing transaction…',
          style: TextStyle(
            fontFamily: 'Sora',
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: kText,
          ),
        ),
      ],
    ),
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

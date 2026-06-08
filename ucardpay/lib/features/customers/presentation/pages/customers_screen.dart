import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(customerListProvider.notifier).loadCustomers(),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddCustomerSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddCustomerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customerListProvider);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('Clients'),
        actions: [
          IconButton(
            onPressed: _showAddCustomerSheet,
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kPurpleLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.person_add_rounded,
                color: kPurpleDark,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          children: [
            FPSearchField(
              controller: _searchCtrl,
              hint: 'Search by name, phone or account…',
              onChanged: ref.read(customerListProvider.notifier).search,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: customers.isEmpty
                  ? _EmptyState(onAdd: _showAddCustomerSheet)
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: customers.length,
                      itemBuilder: (ctx, i) {
                        final c = customers[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: FPCard(
                            padding: const EdgeInsets.all(16),
                            onTap: () =>
                                context.push('/customer-details', extra: c),
                            child: Row(
                              children: [
                                CustomerAvatar(c.initials, radius: 22),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: kText,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        'Acc: ${c.accountNumber}  ·  ${c.phoneNumber}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: kText2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: kText2,
                                  size: 20,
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
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: kPurpleLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.people_outline_rounded,
            size: 48,
            color: kPurpleDark,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'No clients found',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: kText,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Adjust your search or add a new client.',
          style: TextStyle(fontSize: 13, color: kText2),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.person_add_rounded, color: kPurple),
          label: const Text(
            'Add Client',
            style: TextStyle(color: kPurple, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

// ─── Add Customer Bottom Sheet ────────────────────────────────────────────────

class _AddCustomerSheet extends ConsumerStatefulWidget {
  const _AddCustomerSheet();

  @override
  ConsumerState<_AddCustomerSheet> createState() => _AddCustomerSheetState();
}

class _AddCustomerSheetState extends ConsumerState<_AddCustomerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _acctCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _acctCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(customerListProvider.notifier)
          .addCustomer(
            _nameCtrl.text.trim(),
            _phoneCtrl.text.trim(),
            _acctCtrl.text.trim(),
          );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client added successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving client: $e'),
          backgroundColor: kRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Add New Client',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: kText,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline_rounded, color: kText2),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined, color: kText2),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _acctCtrl,
              keyboardType: TextInputType.number,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Account Number (10 digits)',
                prefixIcon: Icon(Icons.credit_card_rounded, color: kText2),
                counterText: '',
              ),
              validator: (v) {
                if (v == null || v.trim().length != 10)
                  return 'Must be exactly 10 digits';
                return null;
              },
            ),
            const SizedBox(height: 20),
            FPButton(
              label: _saving ? 'Saving…' : 'Save Client',
              onTap: _saving ? null : _save,
              icon: Icons.check_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

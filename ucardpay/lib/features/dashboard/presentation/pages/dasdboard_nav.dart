import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';
import 'package:ucardpay/data/services/mock_api_service.dart';
import 'package:ucardpay/features/customers/presentation/pages/customers_screen.dart';
import 'package:ucardpay/features/dashboard/presentation/pages/dashboard.dart';
import 'package:ucardpay/features/profile/presentation/pages/profile_screen.dart';
import 'package:ucardpay/features/transactions/presentation/pages/transactions_screen.dart';

class DashboardShell extends ConsumerWidget {
  const DashboardShell({super.key});

  static const _pages = [
    DashboardScreen(),
    CustomersScreen(),
    TransactionsScreen(),
    ProfileScreen(),
  ];

  static const _labels = ['Home', 'Clients', 'History', 'Profile'];

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.people_alt_rounded,
    Icons.receipt_long_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = ref.watch(navigationIndexProvider);
    final isOnline = ref.watch(connectivityProvider);

    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          ConnectivityBanner(isOnline: isOnline),
          Expanded(
            child: IndexedStack(index: idx, children: _pages),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kCard,
          border: const Border(top: BorderSide(color: kBorder)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: List.generate(_labels.length, (i) {
                final active = idx == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        ref.read(navigationIndexProvider.notifier).state = i,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active ? kPurpleLight : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _icons[i],
                            size: 22,
                            color: active ? kPurpleDark : kText2,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _labels[i],
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: active ? kPurpleDark : kText2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

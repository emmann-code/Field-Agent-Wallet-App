import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ucardpay/features/auth/presentation/pages/load_login.dart';
import 'package:ucardpay/features/auth/presentation/pages/login.dart';
import 'package:ucardpay/features/onboarding/onboardingscreen.dart';
import 'package:ucardpay/features/splash/splashscreen.dart';
import 'package:ucardpay/features/dashboard/presentation/pages/dasdboard_nav.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/features/customers/presentation/pages/customer_details_screen.dart';
import 'package:ucardpay/features/transactions/presentation/pages/create_transaction_screen.dart';
import 'package:ucardpay/features/transactions/presentation/pages/transaction_details_screen.dart';
import 'package:ucardpay/features/transactions/presentation/pages/sync_queue_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardShell()),
      GoRoute(
        path: '/customer-details',
        builder: (context, state) {
          final customer = state.extra as Customer;
          return CustomerDetailsScreen(customer: customer);
        },
      ),
      GoRoute(
        path: '/create-transaction',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          final customer = extra['customer'] as Customer;
          final type = extra['type'] as TransactionType;
          return CreateTransactionScreen(customer: customer, type: type);
        },
      ),
      GoRoute(
        path: '/transaction-details',
        builder: (context, state) {
          final txn = state.extra as LocalTransaction;
          return TransactionDetailsScreen(initialTransaction: txn);
        },
      ),
      GoRoute(path: '/sync-queue', builder: (_, __) => const SyncQueueScreen()),
      GoRoute(
        path: '/login-loading',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return LoginLoading(
            transferFuture: extra?["future"] ?? Future.value(),
            nextRoute: extra?["nextRoute"] ?? "/dashboard",
          );
        },
      ),
    ],
  );
});

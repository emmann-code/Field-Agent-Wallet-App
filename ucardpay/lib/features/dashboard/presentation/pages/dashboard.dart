import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/core/components/widget.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';
import 'package:ucardpay/data/services/app_state_providers.dart';
import 'package:ucardpay/data/services/mock_api_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _hideBalance = false;
  final _fmt = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 2,
  );
  final _shortFmt = NumberFormat.compactCurrency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 0,
  );

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _today() => DateFormat('EEEE, d MMM yyyy').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final agent = ref.watch(agentProvider);
    final stats = ref.watch(dashboardStatsProvider);
    final isOnline = ref.watch(connectivityProvider);
    final isSyncing = ref.watch(syncQueueProvider);
    final txns = ref.watch(transactionListProvider);

    final balance = stats['balance'] as double;
    final totalIn = stats['totalIn'] as double;
    final totalOut = stats['totalOut'] as double;
    final net = stats['net'] as double;
    final pendingCount = stats['pendingCount'] as int;
    final inCount = stats['inCount'] as int;
    final outCount = stats['outCount'] as int;

    if (kDebugMode) {
      debugPrint('[DASHBOARD] Loading Dashboard');
      debugPrint('[DASHBOARD] Current wallet balance: ₦${balance.toStringAsFixed(2)}');
    }

    // Recent 3 transactions for "recent activity"
    final recent = txns.take(3).toList();

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('FieldPay'),
        titleTextStyle: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: kText,
          letterSpacing: -0.3,
        ),
        actions: [
          // Connectivity chip
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isOnline ? kTealLight : kAmberLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: isOnline ? kTeal : kAmber,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isOnline ? Color(0xFF085041) : Color(0xFF854F0B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: kPurple,
        onRefresh: () async {
          await ref.read(transactionListProvider.notifier).loadTransactions();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Greeting ───────────────────────────────────────────────────
              const SizedBox(height: 4),
              Text(
                _today(),
                style: const TextStyle(fontSize: 12, color: kText2),
              ),
              const SizedBox(height: 2),
              Text(
                '${_greeting()}, ${agent?.shortName ?? 'Agent'} 👋',
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: kText,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 16),

              // ── Hero balance card ─────────────────────────────────────────
              _HeroCard(
                balance: balance,
                hide: _hideBalance,
                onToggleHide: () =>
                    setState(() => _hideBalance = !_hideBalance),
                totalIn: totalIn,
                totalOut: totalOut,
                inCount: inCount,
                outCount: outCount,
                shortFmt: _shortFmt,
                fmt: _fmt,
              ),
              const SizedBox(height: 12),

              // ── Sync status card ──────────────────────────────────────────
              _SyncStatusCard(
                isOnline: isOnline,
                isSyncing: isSyncing,
                pendingCount: pendingCount,
                onSyncNow: () => ref.read(syncQueueProvider.notifier).syncAll(),
                onViewQueue: () => context.push('/sync-queue'),
              ),
              const SizedBox(height: 20),

              // ── Summary row ───────────────────────────────────────────────
              const SectionLabel('Today\'s Summary'),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _SummaryTile(
                      label: 'Money In',
                      amount: totalIn,
                      count: inCount,
                      color: kTeal,
                      bg: kTealLight,
                      icon: Icons.arrow_downward_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryTile(
                      label: 'Money Out',
                      amount: totalOut,
                      count: outCount,
                      color: kRed,
                      bg: kRedLight,
                      icon: Icons.arrow_upward_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Quick actions ─────────────────────────────────────────────
              const SectionLabel('Quick Actions'),
              const SizedBox(height: 10),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.55,
                children: [
                  _QuickAction(
                    label: 'New Cash In',
                    icon: Icons.arrow_downward_rounded,
                    iconBg: kTealLight,
                    iconColor: kTeal,
                    onTap: () =>
                        ref.read(navigationIndexProvider.notifier).state = 1,
                  ),
                  _QuickAction(
                    label: 'New Cash Out',
                    icon: Icons.arrow_upward_rounded,
                    iconBg: kRedLight,
                    iconColor: kRed,
                    onTap: () =>
                        ref.read(navigationIndexProvider.notifier).state = 1,
                  ),
                  _QuickAction(
                    label: 'Clients',
                    icon: Icons.people_alt_rounded,
                    iconBg: kPurpleLight,
                    iconColor: kPurpleDark,
                    onTap: () =>
                        ref.read(navigationIndexProvider.notifier).state = 1,
                  ),
                  _QuickAction(
                    label: 'Sync Queue',
                    icon: Icons.cloud_upload_rounded,
                    iconBg: kAmberLight,
                    iconColor: Color(0xFF854F0B),
                    badge: pendingCount > 0 ? '$pendingCount' : null,
                    onTap: () => context.push('/sync-queue'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ── Offline simulator ─────────────────────────────────────────
              _OfflineSimulatorTile(
                isOffline: !isOnline,
                onToggle: () =>
                    ref.read(offlineSimulationProvider.notifier).toggle(),
              ),
              const SizedBox(height: 20),

              // ── Recent activity ───────────────────────────────────────────
              if (recent.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionLabel('Recent Activity'),
                    TextButton(
                      onPressed: () =>
                          ref.read(navigationIndexProvider.notifier).state = 2,
                      child: const Text(
                        'See all',
                        style: TextStyle(
                          fontSize: 13,
                          color: kPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...recent.map((txn) => _RecentTxRow(txn: txn, fmt: _fmt)),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Hero Card ────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final double balance;
  final bool hide;
  final VoidCallback onToggleHide;
  final double totalIn;
  final double totalOut;
  final int inCount;
  final int outCount;
  final NumberFormat shortFmt;
  final NumberFormat fmt;

  const _HeroCard({
    required this.balance,
    required this.hide,
    required this.onToggleHide,
    required this.totalIn,
    required this.totalOut,
    required this.inCount,
    required this.outCount,
    required this.shortFmt,
    required this.fmt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [kPurpleDark, kPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: kPurple.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // background circles
          Positioned(
            right: -30,
            top: -50,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: 20,
            bottom: -40,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'WALLET BALANCE',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
                  ),
                  GestureDetector(
                    onTap: onToggleHide,
                    child: Icon(
                      hide
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: Colors.white.withOpacity(0.7),
                      size: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                hide ? '₦ ••••••••' : fmt.format(balance),
                style: const TextStyle(
                  fontFamily: 'Sora',
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Last updated: ${DateFormat('h:mm a').format(DateTime.now())}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _HeroBadge(
                    icon: Icons.arrow_downward_rounded,
                    label: 'In ${shortFmt.format(totalIn)} ($inCount)',
                  ),
                  const SizedBox(width: 8),
                  _HeroBadge(
                    icon: Icons.arrow_upward_rounded,
                    label: 'Out ${shortFmt.format(totalOut)} ($outCount)',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeroBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 13),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

// ─── Sync Status Card ─────────────────────────────────────────────────────────

class _SyncStatusCard extends StatelessWidget {
  final bool isOnline;
  final bool isSyncing;
  final int pendingCount;
  final VoidCallback onSyncNow;
  final VoidCallback onViewQueue;

  const _SyncStatusCard({
    required this.isOnline,
    required this.isSyncing,
    required this.pendingCount,
    required this.onSyncNow,
    required this.onViewQueue,
  });

  @override
  Widget build(BuildContext context) {
    final allSynced = pendingCount == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isOnline ? kTeal : kAmber,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                Text(
                  allSynced
                      ? 'All transactions are up to date'
                      : '$pendingCount transaction${pendingCount > 1 ? 's' : ''} waiting to sync',
                  style: const TextStyle(fontSize: 12, color: kText2),
                ),
              ],
            ),
          ),
          if (pendingCount > 0)
            GestureDetector(
              onTap: isSyncing ? null : onSyncNow,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: kPurpleLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: isSyncing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kPurpleDark,
                        ),
                      )
                    : const Text(
                        'Sync Now',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kPurpleDark,
                        ),
                      ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: kTealLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_rounded, size: 12, color: kTeal),
                  SizedBox(width: 4),
                  Text(
                    'Live',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: kTeal,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ─── Summary Tile ─────────────────────────────────────────────────────────────

class _SummaryTile extends StatelessWidget {
  final String label;
  final double amount;
  final int count;
  final Color color;
  final Color bg;
  final IconData icon;

  const _SummaryTile({
    required this.label,
    required this.amount,
    required this.count,
    required this.color,
    required this.bg,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.compactCurrency(
      locale: 'en_NG',
      symbol: '₦',
      decimalDigits: 0,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 14),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: kText2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            fmt.format(amount),
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$count transaction${count != 1 ? 's' : ''}',
            style: const TextStyle(fontSize: 11, color: kText2),
          ),
        ],
      ),
    );
  }
}

// ─── Quick Action ─────────────────────────────────────────────────────────────

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final VoidCallback onTap;
  final String? badge;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.onTap,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kCard,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 20),
                  ),
                  if (badge != null) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: kAmberLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF854F0B),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Offline Simulator Tile ───────────────────────────────────────────────────

class _OfflineSimulatorTile extends StatelessWidget {
  final bool isOffline;
  final VoidCallback onToggle;

  const _OfflineSimulatorTile({
    required this.isOffline,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: kCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: kBorder),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kAmberLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.wifi_off_rounded,
            color: Color(0xFF854F0B),
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Simulate Offline Mode',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Test how the app behaves without a connection.',
                style: TextStyle(fontSize: 11, color: kText2),
              ),
            ],
          ),
        ),
        Switch(
          value: isOffline,
          activeColor: kPurple,
          onChanged: (_) => onToggle(),
        ),
      ],
    ),
  );
}

// ─── Recent Tx Row ────────────────────────────────────────────────────────────

class _RecentTxRow extends StatelessWidget {
  final LocalTransaction txn;
  final NumberFormat fmt;

  const _RecentTxRow({required this.txn, required this.fmt});

  @override
  Widget build(BuildContext context) {
    final isIn = txn.isCashIn;
    return Container(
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
                  isIn ? 'Cash In' : 'Cash Out',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                Text(
                  DateFormat('h:mm a').format(txn.createdAt),
                  style: const TextStyle(fontSize: 12, color: kText2),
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
    );
  }
}

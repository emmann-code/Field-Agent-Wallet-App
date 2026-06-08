import 'package:flutter/material.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/data/models/agent_customer_txn_models.dart';

// ─── Status badge ─────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final TransactionStatus status;
  const StatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      TransactionStatus.synced => (kTealLight, Color(0xFF085041), 'Synced'),
      TransactionStatus.pending => (kAmberLight, Color(0xFF854F0B), 'Pending'),
      TransactionStatus.syncing => (kPurpleLight, kPurpleDark, 'Syncing'),
      TransactionStatus.failed => (kRedLight, Color(0xFF791F1F), 'Failed'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

// ─── Connectivity banner ──────────────────────────────────────────────────────

class ConnectivityBanner extends StatelessWidget {
  final bool isOnline;
  const ConnectivityBanner({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    if (isOnline) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: kAmber,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text(
            'You are offline — transactions are being saved locally',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section label ────────────────────────────────────────────────────────────

class SectionLabel extends StatelessWidget {
  final String text;
  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: kText2,
      letterSpacing: 0.8,
    ),
  );
}

// ─── Customer avatar ──────────────────────────────────────────────────────────

class CustomerAvatar extends StatelessWidget {
  final String initials;
  final double radius;
  const CustomerAvatar(this.initials, {super.key, this.radius = 20});

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: kPurpleLight,
    child: Text(
      initials,
      style: TextStyle(
        fontFamily: 'Sora',
        fontSize: radius * 0.65,
        fontWeight: FontWeight.w700,
        color: kPurpleDark,
      ),
    ),
  );
}

// ─── Transaction icon circle ──────────────────────────────────────────────────

class TxIconCircle extends StatelessWidget {
  final bool isCashIn;
  const TxIconCircle({super.key, required this.isCashIn});

  @override
  Widget build(BuildContext context) {
    final color = isCashIn ? kTeal : kRed;
    final bg = isCashIn ? kTealLight : kRedLight;
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(
        isCashIn ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
        color: color,
        size: 20,
      ),
    );
  }
}

// ─── FP card container ────────────────────────────────────────────────────────

class FPCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const FPCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? kBorder),
      ),
      child: child,
    );
    if (onTap == null) return container;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: container,
      ),
    );
  }
}

// ─── Primary / secondary buttons ─────────────────────────────────────────────

class FPButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final Color? textColor;
  final bool outlined;
  final IconData? icon;
  final double height;

  const FPButton({
    super.key,
    required this.label,
    this.onTap,
    this.color,
    this.textColor,
    this.outlined = false,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final bg = color ?? kPurple;
    final fg = textColor ?? Colors.white;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onTap,
              icon: icon != null
                  ? Icon(icon, size: 18)
                  : const SizedBox.shrink(),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: bg,
                side: BorderSide(color: bg, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            )
          : ElevatedButton.icon(
              onPressed: onTap,
              icon: icon != null
                  ? Icon(icon, size: 18, color: fg)
                  : const SizedBox.shrink(),
              label: Text(label, style: TextStyle(color: fg)),
              style: ElevatedButton.styleFrom(
                backgroundColor: onTap == null ? Colors.grey.shade200 : bg,
                foregroundColor: fg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                elevation: 0,
              ),
            ),
    );
  }
}

// ─── Search field ─────────────────────────────────────────────────────────────

class FPSearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;

  const FPSearchField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search_rounded, color: kText2),
      filled: true,
      fillColor: kCard,
      contentPadding: const EdgeInsets.symmetric(vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: kPurple, width: 1.5),
      ),
    ),
  );
}

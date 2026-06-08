import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ucardpay/config/themes/theme.dart';

class LoginLoading extends StatefulWidget {
  final Future<void> transferFuture;
  final String nextRoute;

  const LoginLoading({
    super.key,
    required this.transferFuture,
    required this.nextRoute,
  });

  @override
  State<LoginLoading> createState() => _LoginLoadingState();
}

class _LoginLoadingState extends State<LoginLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _navigate();
  }

  Future<void> _navigate() async {
    try {
      // Wait for both the future AND the minimum 3s display time
      await Future.wait([
        widget.transferFuture,
        Future.delayed(const Duration(seconds: 3)),
      ]);

      if (mounted) {
        context.go(widget.nextRoute);
      }
    } catch (e) {
      // If the future fails, go back so the user can retry
      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white),
                SizedBox(width: 8),
                Text('Something went wrong. Please try again.'),
              ],
            ),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            final glow = _glowAnimation.value;

            return Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: purplePrimary.withOpacity(glow),
                    blurRadius: 20 * glow,
                    spreadRadius: 2 * glow,
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 70,
                backgroundColor: Colors.white,
                child: Image.asset(
                  'assets/logos/fieldpay_logo.png',
                  height: 50,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

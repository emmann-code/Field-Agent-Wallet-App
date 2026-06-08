import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:ucardpay/config/routes/router.dart';
import 'package:ucardpay/config/themes/theme.dart';
import 'package:ucardpay/data/services/app_preferences.dart';
import 'package:ucardpay/core/storage/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
 
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
 
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}
 
class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  late AnimationController _bgController;
  bool _isDisposed = false;
  final _storage = SecureStorage();
 
  String _displayedText = '';
  final String _fullText = 'FieldPay';
 
  void onboarding() {
    ref.read(routerProvider).go('/onboarding');
  }
 
  void dashboard() {
    ref.read(routerProvider).go('/dashboard');
  }
 
  @override
  void initState() {
    super.initState();
    // Run initialization async
    _initializeApp();
 
    // Navigate after delay
    Timer(const Duration(seconds: 4), () async {
      if (!mounted) return;
 
      if (kDebugMode) {
        debugPrint('[AUTH] Checking stored session');
      }
 
      final isLoggedIn = await _storage.getString("isLoggedIn");
      final isFirstLaunch = await AppPreferences.isFirstLaunch();
      final isOnboardingCompleted =
          await AppPreferences.isOnboardingCompleted();
 
      if (context.mounted) {
        if (isLoggedIn == "true") {
          if (kDebugMode) {
            debugPrint('[AUTH] Token found and valid');
            debugPrint('[AUTH] Navigating to Dashboard');
          }
          // User is logged in, go to dashboard
          ref.read(routerProvider).go('/dashboard');
        } else if (!isOnboardingCompleted && isFirstLaunch) {
          if (kDebugMode) {
            debugPrint('[AUTH] Token expired / not found');
            debugPrint('[AUTH] Redirecting to Onboarding');
          }
          // First launch and onboarding not completed, show onboarding
          await AppPreferences.setFirstLaunchComplete();
          ref.read(routerProvider).go('/onboarding');
        } else {
          if (kDebugMode) {
            debugPrint('[AUTH] Token expired / not found');
            debugPrint('[AUTH] Redirecting to Login');
          }
          // Not first launch or onboarding completed, go to login
          ref.read(routerProvider).go('/login');
        }
      }
    });

    // animations setup...
    _setupAnimations();
  }

  Future<void> _initializeApp() async {
    final storage = SecureStorage();
  }

  void _setupAnimations() {
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );
    _opacityAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));
    _logoController.forward();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _startTypewriter();
  }

  void _startTypewriter() async {
    for (int i = 0; i <= _fullText.length; i++) {
      await Future.delayed(const Duration(milliseconds: 90));
      if (!mounted || _isDisposed) return;
      setState(() {
        _displayedText = _fullText.substring(0, i);
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _logoController.dispose();
    _glowController.dispose();
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!mounted || _isDisposed) return const SizedBox.shrink();
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return CustomPaint(
            painter: _AnimatedBackgroundPainter(_bgController.value),
            child: child,
          );
        },
        child: Stack(
          children: [
            ...List.generate(
              3,
              (i) => _FloatingCircle(index: i, controller: _bgController),
            ),

            Align(
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      return Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withAlpha(20),
                              blurRadius: 32 * _glowAnimation.value,
                              spreadRadius: 12 * _glowAnimation.value,
                            ),
                          ],
                          shape: BoxShape.circle,
                        ),
                        child: child,
                      );
                    },
                    child: const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 28),
                  AnimatedBuilder(
                    animation: _logoController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Opacity(
                          opacity: _opacityAnimation.value,
                          child: Column(
                            children: [
                              Text(
                                _displayedText,
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Catchphrase
                              Text(
                                'Reliable Offline Agent Wallet',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _AnimatedDots(isParentDisposed: _isDisposed),
                            ],
                          ),
                        ),
                      );
                    },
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

class _AnimatedBackgroundPainter extends CustomPainter {
  final double value;
  _AnimatedBackgroundPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [kPurpleDark, kPurpleDark.withOpacity(0.9)],
    );
    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _AnimatedBackgroundPainter oldDelegate) => true;
}

class _FloatingCircle extends StatelessWidget {
  final int index;
  final AnimationController controller;
  const _FloatingCircle({required this.index, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final double t = controller.value;
        final double dx = 80.0 + 90.0 * index + 30.0 * sin(t * 2 * pi + index);
        final double dy =
            180.0 + 70.0 * index + 20.0 * cos(t * 2 * pi + index * 2);
        return Positioned(
          left: dx,
          top: dy,
          child: Opacity(
            opacity: 0.08 + 0.05 * index,
            child: Container(
              width: 60 + 12.0 * index,
              height: 60 + 12.0 * index,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.1),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AnimatedDots extends StatefulWidget {
  final bool isParentDisposed;
  const _AnimatedDots({this.isParentDisposed = false});
  @override
  State<_AnimatedDots> createState() => _AnimatedDotsState();
}

class _AnimatedDotsState extends State<_AnimatedDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!mounted || _isDisposed || widget.isParentDisposed) {
      return const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        int active = (_controller.value * 3).floor() % 3;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (i) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: i == active
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

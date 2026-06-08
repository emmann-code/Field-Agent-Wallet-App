import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ucardpay/config/routes/router.dart';
import 'package:ucardpay/data/services/app_preferences.dart';

class _Palette {
  static const ink = Color(0xFF0A0A0F);
  static const inkDeep = Color(0xFF14141C);
  static const inkSurface = Color(0xFF1E1E2A);
  static const violet = Color(0xFF5D38F5);
  static const violetGlow = Color(0xFF8C70FF);
  static const snowWhite = Color(0xFFF8F6F2);
  static const snowDim = Color(0xFFBBB9B5);
  static const glassBorder = Color(0x22FFFFFF);
  static const glassBody = Color(0x10FFFFFF);
  static const green = Color.fromARGB(255, 10, 170, 77);
}

class _OnboardSlide {
  final String image;
  final String eyebrow;
  final String headline;
  final String body;
  final Color accent;
  final IconData icon;

  const _OnboardSlide({
    required this.image,
    required this.eyebrow,
    required this.headline,
    required this.body,
    required this.accent,
    required this.icon,
  });
}

const _slides = [
  _OnboardSlide(
    image: 'assets/onboard/onbaord 1.jpg',
    eyebrow: 'Welcome',
    headline: 'Offline-First\nAgent Banking.',
    body:
        'FieldPay enables agents to record and manage transactions with or without internet connectivity.',
    accent: _Palette.violet,
    icon: Icons.offline_bolt_rounded,
  ),
  _OnboardSlide(
    image: 'assets/onboard/onbaord 2.jpeg',
    eyebrow: 'Integrity',
    headline: 'No Transaction\nEver Lost.',
    body:
        'Ensure every Cash In and Cash Out is securely queued and never duplicated using unique local identifiers.',
    accent: _Palette.green,
    icon: Icons.verified_user_rounded,
  ),
  _OnboardSlide(
    image: 'assets/onboard/onbaord 3.jpg',
    eyebrow: 'Sync',
    headline: 'Automatic\nSynchronization.',
    body:
        'Transactions automatically sync to the server once a connection is detected. Manual trigger is always available.',
    accent: _Palette.violetGlow,
    icon: Icons.sync_rounded,
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageCtrl = PageController();
  int _current = 0;

  late AnimationController _entryCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _slideCtrl;

  late Animation<double> _fadeIn;
  late Animation<double> _slideUp;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _slideCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeIn = CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOut);
    _slideUp = Tween<double>(
      begin: 40,
      end: 0,
    ).animate(CurvedAnimation(parent: _entryCtrl, curve: Curves.easeOutCubic));
    _pulse = Tween<double>(
      begin: 0.96,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _entryCtrl.forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _pulseCtrl.dispose();
    _slideCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    await AppPreferences.setOnboardingCompleted(true);
    ref.read(routerProvider).go('/login');
  }

  Future<void> _onNext() async {
    if (_current < _slides.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      await _navigate();
    }
  }

  void _onPageChanged(int index) {
    setState(() => _current = index);
    _entryCtrl.reset();
    _entryCtrl.forward();
  }

  @override
  Widget build(BuildContext context) {
    final slide = _slides[_current];
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: _Palette.ink,
      body: Stack(
        children: [
          // ── Fullscreen photo layer ──────────────────────────────────────
          PageView.builder(
            controller: _pageCtrl,
            physics: const BouncingScrollPhysics(),
            itemCount: _slides.length,
            onPageChanged: _onPageChanged,
            itemBuilder: (_, i) {
              return _PhotoLayer(slide: _slides[i], size: size);
            },
          ),

          // ── Gradient scrim (bottom-heavy) ──────────────────────────────
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.28, 0.55, 1.0],
                  colors: [
                    _Palette.ink.withOpacity(0.55),
                    _Palette.ink.withOpacity(0.10),
                    _Palette.ink.withOpacity(0.72),
                    _Palette.ink.withOpacity(0.97),
                  ],
                ),
              ),
            ),
          ),

          // ── Decorative animated ring behind icon ───────────────────────
          Positioned(
            top: size.height * 0.38,
            left: 0,
            right: 0,
            child: Center(
              child: _AnimatedRing(color: slide.accent, pulseAnim: _pulse),
            ),
          ),

          // ── Floating icon badge ────────────────────────────────────────
          Positioned(
            top: size.height * 0.38,
            left: 0,
            right: 0,
            child: Center(
              child: FadeTransition(
                opacity: _fadeIn,
                child: _IconBadge(icon: slide.icon, accent: slide.accent),
              ),
            ),
          ),

          // ── Top bar: logo + skip ───────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Logo wordmark
                    RichText(
                      text: const TextSpan(
                        children: [
                          TextSpan(
                            text: 'Field',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: _Palette.snowWhite,
                              letterSpacing: -0.5,
                            ),
                          ),
                          TextSpan(
                            text: 'Pay',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 22,
                              fontWeight: FontWeight.w400,
                              color: _Palette.violetGlow,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Skip button
                    GestureDetector(
                      onTap: _navigate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _Palette.glassBorder,
                            width: 1.0,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          color: _Palette.glassBody,
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _Palette.snowDim,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Bottom content card ────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Eyebrow label
                    FadeTransition(
                      opacity: _fadeIn,
                      child: AnimatedBuilder(
                        animation: _slideUp,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, _slideUp.value),
                          child: child,
                        ),
                        child: _EyebrowLabel(
                          text: slide.eyebrow,
                          color: slide.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Headline
                    FadeTransition(
                      opacity: _fadeIn,
                      child: AnimatedBuilder(
                        animation: _slideUp,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, _slideUp.value * 1.3),
                          child: child,
                        ),
                        child: Text(
                          slide.headline,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            color: _Palette.snowWhite,
                            letterSpacing: -1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Body copy
                    FadeTransition(
                      opacity: _fadeIn,
                      child: AnimatedBuilder(
                        animation: _slideUp,
                        builder: (_, child) => Transform.translate(
                          offset: Offset(0, _slideUp.value * 1.6),
                          child: child,
                        ),
                        child: Text(
                          slide.body,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                            color: _Palette.snowDim,
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Dots + CTA row
                    FadeTransition(
                      opacity: _fadeIn,
                      child: Row(
                        children: [
                          // Step dots
                          _StepDots(
                            count: _slides.length,
                            current: _current,
                            accent: slide.accent,
                          ),
                          const Spacer(),
                          // CTA button
                          _CTAButton(
                            isLast: _current == _slides.length - 1,
                            accent: slide.accent,
                            onTap: _onNext,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoLayer extends StatelessWidget {
  final _OnboardSlide slide;
  final Size size;

  const _PhotoLayer({required this.slide, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Image.asset(
        slide.image,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (_, __, ___) => Container(color: _Palette.inkDeep),
      ),
    );
  }
}

class _AnimatedRing extends StatelessWidget {
  final Color color;
  final Animation<double> pulseAnim;

  const _AnimatedRing({required this.color, required this.pulseAnim});

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: pulseAnim,
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withOpacity(0.35), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.25),
              blurRadius: 32,
              spreadRadius: 8,
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color accent;

  const _IconBadge({required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _Palette.glassBorder, width: 1.0),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent.withOpacity(0.28), _Palette.glassBody],
            ),
          ),
          child: Icon(icon, color: accent, size: 32),
        ),
      ),
    );
  }
}

class _EyebrowLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _EyebrowLabel({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: 2.5,
          ),
        ),
      ],
    );
  }
}

class _StepDots extends StatelessWidget {
  final int count;
  final int current;
  final Color accent;

  const _StepDots({
    required this.count,
    required this.current,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          margin: const EdgeInsets.only(right: 6),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: isActive ? accent : _Palette.snowWhite.withOpacity(0.25),
          ),
        );
      }),
    );
  }
}

class _CTAButton extends StatefulWidget {
  final bool isLast;
  final Color accent;
  final VoidCallback onTap;

  const _CTAButton({
    required this.isLast,
    required this.accent,
    required this.onTap,
  });

  @override
  State<_CTAButton> createState() => _CTAButtonState();
}

class _CTAButtonState extends State<_CTAButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _press;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.92,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double iconWidth = 56;
    const double labelWidth = 160;

    return GestureDetector(
      onTapDown: (_) => _press.reverse(),
      onTapUp: (_) {
        _press.forward();
        widget.onTap();
      },
      onTapCancel: () => _press.forward(),
      child: ScaleTransition(
        scale: _press,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOutCubic,
          height: 56,
          width: widget.isLast ? labelWidth : iconWidth,
          decoration: BoxDecoration(
            color: widget.accent,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: widget.accent.withOpacity(0.45),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: widget.isLast
                    ? const Text(
                        'Get Started',
                        key: ValueKey('label'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      )
                    : const Icon(
                        Icons.arrow_forward_rounded,
                        key: ValueKey('icon'),
                        color: Colors.white,
                        size: 24,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

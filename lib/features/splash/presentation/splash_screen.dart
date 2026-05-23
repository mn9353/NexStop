import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/storage/shared_prefs_provider.dart';
import '../../../core/theme/app_colors.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoIntroCtrl;
  late final AnimationController _ringCtrl;
  late final AnimationController _glowCtrl;
  late final AnimationController _progressCtrl;

  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _glowPulse;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();

    _logoIntroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _logoOpacity =
        CurvedAnimation(parent: _logoIntroCtrl, curve: Curves.easeOutCubic);
    _logoSlide =
        Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(
      CurvedAnimation(parent: _logoIntroCtrl, curve: Curves.easeOutCubic),
    );
    _glowPulse = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut),
    );

    _progress = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 0.0, end: 0.35)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 25),
      TweenSequenceItem(
          tween: Tween(begin: 0.35, end: 0.70)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 35),
      TweenSequenceItem(
          tween: Tween(begin: 0.70, end: 1.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
    ]).animate(_progressCtrl);

    _logoIntroCtrl.forward();
    _progressCtrl.forward();
    _progressCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        final prefs = ref.read(sharedPreferencesProvider);
        final onboardingSeen = prefs.getBool('onboarding_seen') ?? false;
        context
            .go(onboardingSeen ? AppRoutes.permissions : AppRoutes.onboarding);
      }
    });
  }

  @override
  void dispose() {
    _logoIntroCtrl.dispose();
    _ringCtrl.dispose();
    _glowCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: AppColors.background),

          // Ambient glow (radial, blurred, pulsing) from bottom.
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: _glowPulse,
              builder: (context, _) {
                return Transform.scale(
                  scale: lerpDouble(1.0, 1.1, (_glowPulse.value - 0.5) / 0.5) ??
                      1.0,
                  child: Opacity(
                    opacity: _glowPulse.value,
                    child: SizedBox(
                      height: 420,
                      width: MediaQuery.sizeOf(context).width * 3,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: RadialGradient(
                            radius: 0.7,
                            colors: [
                              Color.fromRGBO(93, 95, 239, 0.15),
                              Color.fromRGBO(15, 15, 15, 0.0),
                            ],
                          ),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          SafeArea(
            child: Center(
              child: SlideTransition(
                position: _logoSlide,
                child: FadeTransition(
                  opacity: _logoOpacity,
                  child: _LogoBlock(ringRotation: _ringCtrl),
                ),
              ),
            ),
          ),

          // Bottom loading indicator.
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (context, _) {
                        return _ThinProgressBar(value: _progress.value);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'INITIALIZING PRECISION ENGINE',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.outlineVariant,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogoBlock extends StatelessWidget {
  const _LogoBlock({required this.ringRotation});

  final Animation<double> ringRotation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 170,
          width: 170,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: ringRotation,
                child: const _TechRing(
                    size: 120,
                    dashed: false,
                    strokeOpacity: 0.10,
                    durationSeconds: 10),
              ),
              RotationTransition(
                turns: ReverseAnimation(
                    ringRotation.drive(Tween(begin: 0.0, end: 0.5))),
                child: const _TechRing(
                    size: 140,
                    dashed: true,
                    strokeOpacity: 0.10,
                    durationSeconds: 20),
              ),
              const _GlassLogoPlate(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: _GeometricNLogo(size: 80),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'NexStop',
          style: textTheme.displaySmall?.copyWith(
            fontSize: 48,
            height: 56 / 48,
            letterSpacing: -0.96,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Never Miss Your Stop',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 16,
            height: 24 / 16,
            letterSpacing: 3.2,
            fontWeight: FontWeight.w400,
            color: AppColors.outline,
          ),
        ),
      ],
    );
  }
}

class _ThinProgressBar extends StatelessWidget {
  const _ThinProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration:
                  BoxDecoration(color: Color.fromRGBO(255, 255, 255, 0.05)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0, 1),
                child: const DecoratedBox(
                    decoration:
                        BoxDecoration(color: AppColors.primaryContainer)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechRing extends StatelessWidget {
  const _TechRing({
    required this.size,
    required this.dashed,
    required this.strokeOpacity,
    required this.durationSeconds,
  });

  final double size;
  final bool dashed;
  final double strokeOpacity;
  final int durationSeconds;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CustomPaint(
        painter: _RingPainter(
          dashed: dashed,
          color: AppColors.primary.withValues(alpha: strokeOpacity),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.dashed, required this.color});

  final bool dashed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;

    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.shortestSide / 2;

    if (!dashed) {
      canvas.drawCircle(center, radius, paint);
      return;
    }

    const dashCount = 64;
    const dashSweep = (2 * 3.141592653589793) / dashCount;
    const dashOn = 0.45;

    for (var i = 0; i < dashCount; i++) {
      final start = i * dashSweep;
      const sweep = dashSweep * dashOn;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.dashed != dashed || oldDelegate.color != color;
  }
}

class _GlassLogoPlate extends StatelessWidget {
  const _GlassLogoPlate({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: const Color.fromRGBO(255, 255, 255, 0.05)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GeometricNLogo extends StatelessWidget {
  const _GeometricNLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CustomPaint(painter: _NLogoPainter()),
    );
  }
}

class _NLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Path translated from the SVG mask in the design HTML.
    // ViewBox: 0 0 24 24
    final scaleX = size.width / 24;
    final scaleY = size.height / 24;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final path = Path()
      ..moveTo(21, 21)
      ..lineTo(17, 21)
      ..lineTo(7, 7)
      ..lineTo(7, 21)
      ..lineTo(3, 21)
      ..lineTo(3, 3)
      ..lineTo(7, 3)
      ..lineTo(17, 17)
      ..lineTo(17, 3)
      ..lineTo(21, 3)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.primaryContainer],
      ).createShader(const Rect.fromLTWH(0, 0, 24, 24));

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

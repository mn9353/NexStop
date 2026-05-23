import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/storage/shared_prefs_provider.dart';
import '../../../core/theme/app_colors.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _steps = 3;

  final _controller = PageController();
  var _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (_index < _steps - 1) {
      await _controller.nextPage(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic);
      return;
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool('onboarding_seen', true);
    if (mounted) context.go(AppRoutes.permissions);
  }

  Future<void> _goPrev() async {
    if (_index <= 0) return;
    await _controller.previousPage(
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: Stack(
        children: [
          // Carousel.
          PageView(
            controller: _controller,
            onPageChanged: (value) => setState(() => _index = value),
            children: const [
              _OnboardingSlide(
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuCpTyGWiiyTUYEq10Pfx4r24STDZ2nmZA6-TvlnT5FT7aRPnglYlWjY3yEsSzcMLvfwswTZMKgpXJxjU38OeVXHvIyv5-84qz23SboiXLVx6jO9GK-t6RdsX2SRELSSyeWb85TQ7XgB4A9ktzxVUFj2RT89DWwTypeTo9PHNiJ1TPxcTTXNmO_pZXyVr5Ljzj_wzb2PtV8yinOlv2kWdLwEu7se1WKXjE5sIlY1QtIcwStV2ktWk5tZUEFDD-g2l8j8mbh7CLvXuRo',
                badgeIcon: Icons.bedtime_outlined,
                badgeLabel: 'NIGHT COMMUTE',
                title: 'Sleep with Confidence',
                description:
                    "Our intelligent monitoring ensures you never miss your stop. Rest easy knowing we'll wake you up precisely when you need it.",
              ),
              _OnboardingSlide(
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBQSTua0h3s37EJdlxa0GH9e3Z_VuQCxZiUNYPMq8HPuXHK_o0RLrgHFScmyYQdLbSMsn7UND5KNm56iF5yBTuwfYKzKZ7OrW_WUpX7UvrZMfgfL1rjjOP0VdLUBX8pvrPqeGlvPlc2zEkhMs8eTOwGlJbWN9_-h7-b2-1YgT2L_ujNye9mD2xUNxpdd_rn0uZAbHMGL6iveHva0X9zSEHBYDiZ1fdxzlagggyJMI_uXelxPFv74vFoOKcBvwrj20vEBRUuDZjCy3k',
                badgeIcon: Icons.location_on_outlined,
                badgeLabel: 'PRECISION GEOCENCING',
                title: 'Smart GPS Alarms',
                description:
                    'Unlike time-based alarms, NexStop triggers based on your physical location. Perfect for delays or route changes.',
                foreground: _PulsingGeofence(),
                imageOpacity: 0.60,
              ),
              _OnboardingSlide(
                imageUrl:
                    'https://lh3.googleusercontent.com/aida-public/AB6AXuBDHcVSWe2gNKAUv1ilJkWRdJ4BpP392PE0aIwZ_bQTzDHsczBb8HezoYJ11MlbKXtKxktAfOUKShedz5TECXUtmH8wpLAWNFcMx6qjYGHg0MdvYn5zqTkD6lRjpBIWuPuprCmZH_xGKWqQAdJVrXahVDG0UoqdLVts_wUmaK05UnTd9vT5_iKhOrxeExJ2CuXRW9wJrX9PkGKcKdCgcowvcmIClUgQk7dg-ttQj8aFHCvpGGcnnkiAs_T0sIiKziagdvFeyJXK2tM',
                badgeIcon: Icons.directions_transit_outlined,
                badgeLabel: 'UNIVERSAL COVERAGE',
                title: 'Every Transit Mode',
                description:
                    "Whether it's your daily commute or a cross-country journey, NexStop covers all global transit networks.",
                extra: _TransitModeRow(),
              ),
            ],
          ),

          // Progress indicators.
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 20, top: 24),
                child: Row(
                  children: List.generate(_steps, (i) {
                    final active = i == _index;
                    return Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: EdgeInsets.only(right: i == _steps - 1 ? 0 : 8),
                        height: 6,
                        decoration: BoxDecoration(
                          color: active
                              ? AppColors.primary
                              : const Color.fromRGBO(255, 255, 255, 0.20),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),

          // Bottom controls.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [AppColors.background, Color(0x000F0F0F)],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        maxWidth: size.width < 520 ? double.infinity : 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _PrimaryCtaButton(
                          text: _index == _steps - 1
                              ? 'Go to Dashboard'
                              : 'Get Started',
                          onPressed: _goNext,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AnimatedOpacity(
                              opacity: _index > 0 ? 1 : 0,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: _index == 0,
                                child: TextButton(
                                  onPressed: _goPrev,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.chevron_left,
                                          color: AppColors.outline),
                                      const SizedBox(width: 4),
                                      Text(
                                        'BACK',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              letterSpacing: 1.6,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.outline,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            AnimatedOpacity(
                              opacity: _index == _steps - 1 ? 0 : 1,
                              duration: const Duration(milliseconds: 250),
                              child: IgnorePointer(
                                ignoring: _index == _steps - 1,
                                child: TextButton(
                                  onPressed: _goNext,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'NEXT',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              letterSpacing: 1.6,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.outline,
                                            ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.chevron_right,
                                          color: AppColors.outline),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryCtaButton extends StatefulWidget {
  const _PrimaryCtaButton({required this.text, required this.onPressed});

  final String text;
  final VoidCallback onPressed;

  @override
  State<_PrimaryCtaButton> createState() => _PrimaryCtaButtonState();
}

class _PrimaryCtaButtonState extends State<_PrimaryCtaButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: 28,
          height: 36 / 28,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFFAF7FF),
        );

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 18),
              backgroundColor: AppColors.primaryContainer,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: widget.onPressed,
            child: Text(widget.text, style: style, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.imageUrl,
    required this.badgeIcon,
    required this.badgeLabel,
    required this.title,
    required this.description,
    this.foreground,
    this.extra,
    this.imageOpacity,
  });

  final String imageUrl;
  final IconData badgeIcon;
  final String badgeLabel;
  final String title;
  final String description;
  final Widget? foreground;
  final Widget? extra;
  final double? imageOpacity;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background image.
        Opacity(
          opacity: imageOpacity ?? 1,
          child: Image.network(
            imageUrl,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const ColoredBox(color: AppColors.surface);
            },
            errorBuilder: (context, error, stackTrace) {
              return const ColoredBox(color: AppColors.surface);
            },
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x00000000),
                Color.fromRGBO(15, 15, 15, 0.20),
                AppColors.background,
              ],
              stops: [0, 0.55, 1],
            ),
          ),
        ),
        if (foreground != null) foreground!,

        // Glass panel content.
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 128),
              child: _GlassPanel(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(badgeIcon, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            badgeLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.primary,
                              letterSpacing: 1.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        title,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 28,
                          height: 36 / 28,
                          letterSpacing: -0.28,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      if (extra != null) ...[
                        const SizedBox(height: 12),
                        extra!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color.fromRGBO(26, 26, 26, 0.70),
            borderRadius: BorderRadius.circular(12),
            border:
                Border.all(color: const Color.fromRGBO(255, 255, 255, 0.08)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _PulsingGeofence extends StatefulWidget {
  const _PulsingGeofence();

  @override
  State<_PulsingGeofence> createState() => _PulsingGeofenceState();
}

class _PulsingGeofenceState extends State<_PulsingGeofence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_ctrl.value);
          final size = lerpDouble(160, 192, t) ?? 176;
          final opacity = lerpDouble(0.22, 0.34, t) ?? 0.28;
          return Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.10),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: opacity),
                  width: 2),
            ),
            alignment: Alignment.center,
            child: Container(
              height: 16,
              width: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryContainer.withValues(alpha: 0.40),
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TransitModeRow extends StatelessWidget {
  const _TransitModeRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: _TransitModeCard(icon: Icons.train, label: 'TRAIN')),
        SizedBox(width: 12),
        Expanded(
            child: _TransitModeCard(icon: Icons.directions_bus, label: 'BUS')),
        SizedBox(width: 12),
        Expanded(
            child: _TransitModeCard(icon: Icons.local_taxi, label: 'TAXI')),
      ],
    );
  }
}

class _TransitModeCard extends StatelessWidget {
  const _TransitModeCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.05)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

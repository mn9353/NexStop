import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class NexStopBottomNav extends StatelessWidget {
  const NexStopBottomNav({
    super.key,
    required this.activeIndex,
    required this.onFabPressed,
    this.onItemTapped,
  });

  final int activeIndex;
  final VoidCallback onFabPressed;
  final ValueChanged<int>? onItemTapped;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Home',
                      active: activeIndex == 0,
                      onTap: () => onItemTapped?.call(0),
                    ),
                    _NavItem(
                      icon: Icons.search_rounded,
                      label: 'Search',
                      active: activeIndex == 1,
                      onTap: () => onItemTapped?.call(1),
                    ),
                    const SizedBox(width: 56),
                    _NavItem(
                      icon: Icons.bar_chart_rounded,
                      label: 'Stats',
                      active: activeIndex == 3,
                      onTap: () => onItemTapped?.call(3),
                    ),
                    _NavItem(
                      icon: Icons.person_rounded,
                      label: 'Profile',
                      active: activeIndex == 4,
                      onTap: () => onItemTapped?.call(4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 24,
            child: _CenterFab(onPressed: onFabPressed),
          ),
        ],
      ),
    );
  }
}

class _CenterFab extends StatefulWidget {
  const _CenterFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_CenterFab> createState() => _CenterFabState();
}

class _CenterFabState extends State<_CenterFab> {
  var _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        scale: _down ? 0.96 : 1,
        child: Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF6A73FF),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6A73FF).withOpacity(0.35),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF3BE27D) : const Color(0xFF64646E);
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


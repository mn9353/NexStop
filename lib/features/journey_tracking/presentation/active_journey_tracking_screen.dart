import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/nexstop_bottom_nav.dart';
import '../application/journey_provider.dart';

class ActiveJourneyTrackingScreen extends ConsumerWidget {
  const ActiveJourneyTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final journey = ref.watch(activeJourneyProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: NetworkImage(
                      'https://images.unsplash.com/photo-1548345680-f5475ea5df84?auto=format&fit=crop&w=1400&q=60',
                    ),
                    fit: BoxFit.cover,
                    colorFilter: ColorFilter.mode(Color.fromRGBO(0, 0, 0, 0.55), BlendMode.darken),
                  ),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.fromRGBO(0, 0, 0, 0.25), AppColors.background],
                    stops: [0, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color.fromRGBO(0, 0, 0, 0.00), Color.fromRGBO(15, 15, 15, 0.94)],
                    stops: [0.25, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const _Avatar(size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'London, UK',
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Central Line • Eastbound',
                              style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF111111),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.08)),
                        ),
                        child: Row(
                          children: [
                            Container(height: 6, width: 6, decoration: const BoxDecoration(color: Color(0xFF3BE27D), shape: BoxShape.circle)),
                            const SizedBox(width: 6),
                            Text('LIVE', style: textTheme.labelSmall?.copyWith(color: const Color(0xFF3BE27D), fontWeight: FontWeight.w900, letterSpacing: 0.6)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert_rounded)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      _MiniStatusPill(
                        icon: Icons.signal_cellular_alt_rounded,
                        text: 'GPS Stable',
                        accent: Color(0xFF3BE27D),
                      ),
                      SizedBox(width: 12),
                      _MiniStatusPill(
                        icon: Icons.battery_full_rounded,
                        text: '94%',
                        accent: Color(0xFFB7B7C3),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'ACTIVE JOURNEY TRACKING',
                    style: textTheme.labelSmall?.copyWith(
                      color: const Color(0xFF8B8B96),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _BottomSheetCard(
                    arrivingText: journey == null ? 'Arriving in --' : 'Arriving in ${journey.etaMinutes}m',
                    subtitleText: journey?.remainingDistanceText ?? 'No active trip',
                    alarmArmed: journey?.alarmArmed ?? false,
                    onEdit: journey == null ? null : () => context.push(AppRoutes.alarmConfiguration),
                    onCancel: journey == null
                        ? null
                        : () {
                            ref.read(activeJourneyProvider.notifier).state = null;
                            context.go(AppRoutes.home);
                          },
                  ),
                  const SizedBox(height: 110),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NexStopBottomNav(
        activeIndex: 0,
        onFabPressed: () => context.push(AppRoutes.destinationSearch),
        onItemTapped: (i) {
          if (i == 1) context.push(AppRoutes.destinationSearch);
        },
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(colors: [Color(0xFF2E2E34), Color(0xFF151518)]),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.08)),
      ),
      child: const Icon(Icons.person, size: 18, color: Color(0xFFB7B7C3)),
    );
  }
}

class _MiniStatusPill extends StatelessWidget {
  const _MiniStatusPill({required this.icon, required this.text, required this.accent});

  final IconData icon;
  final String text;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF151515),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: accent),
          const SizedBox(width: 8),
          Text(text, style: textTheme.labelSmall?.copyWith(color: accent == const Color(0xFF3BE27D) ? const Color(0xFF3BE27D) : const Color(0xFFB7B7C3), fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _BottomSheetCard extends StatelessWidget {
  const _BottomSheetCard({
    required this.arrivingText,
    required this.subtitleText,
    required this.alarmArmed,
    required this.onEdit,
    required this.onCancel,
  });

  final String arrivingText;
  final String subtitleText;
  final bool alarmArmed;
  final VoidCallback? onEdit;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(arrivingText, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.4)),
                    const SizedBox(height: 6),
                    Text(subtitleText, style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96))),
                  ],
                ),
              ),
              if (alarmArmed)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F2B1B),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFF245B3B)),
                  ),
                  child: Text(
                    'Alarm\nArmed',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall?.copyWith(color: const Color(0xFF3BE27D), fontWeight: FontWeight.w900, height: 1.05),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('START', style: textTheme.labelSmall?.copyWith(color: const Color(0xFF6E6E7A), fontWeight: FontWeight.w900, letterSpacing: 0.8)),
              Text('WATERLOO', style: textTheme.labelSmall?.copyWith(color: const Color(0xFF6E6E7A), fontWeight: FontWeight.w900, letterSpacing: 0.8)),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(height: 4, decoration: BoxDecoration(color: const Color(0xFF2A2A33), borderRadius: BorderRadius.circular(999))),
              FractionallySizedBox(
                widthFactor: 0.62,
                child: Container(height: 4, decoration: BoxDecoration(color: const Color(0xFF7B78FF), borderRadius: BorderRadius.circular(999))),
              ),
              Positioned(
                left: MediaQuery.sizeOf(context).width * 0.42,
                child: Container(
                  height: 16,
                  width: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC8C9FF),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: const Color(0xFFC8C9FF).withOpacity(0.22), blurRadius: 16, offset: const Offset(0, 8))],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: const Color(0xFFB7B7C3),
                    side: const BorderSide(color: Color.fromRGBO(255, 255, 255, 0.10)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: const Color(0xFF161616),
                  ),
                  icon: const Icon(Icons.edit_rounded, size: 18),
                  label: Text('Edit Alarm', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    foregroundColor: const Color(0xFFFF7A7A),
                    side: const BorderSide(color: Color.fromRGBO(255, 122, 122, 0.25)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    backgroundColor: const Color(0xFF161616),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text('Cancel Trip', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


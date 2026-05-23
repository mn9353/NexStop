import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../features/destination_search/application/destination_providers.dart';
import '../../../features/journey_tracking/application/journey_provider.dart';
import '../../../features/journey_tracking/application/journey_state.dart';
import '../application/alarm_config_notifier.dart';

class AlarmConfigurationScreen extends ConsumerWidget {
  const AlarmConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final destination = ref.watch(selectedDestinationProvider);
    final config = ref.watch(alarmConfigProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
              children: [
                Row(
                  children: [
                    const Icon(Icons.alarm_rounded, color: Color(0xFFB7B7C3), size: 20),
                    const SizedBox(width: 10),
                    Text('NexStop', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text('London, UK', style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96))),
                    const SizedBox(width: 10),
                    const _Avatar(size: 28),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Set Your Wake-Up Alarm',
                  style: textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.6,
                    color: const Color(0xFFBFC2FF),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.access_time_rounded, size: 16, color: Color(0xFFB7B7C3)),
                    const SizedBox(width: 8),
                    Text(
                      'Estimated arrival in 42 minutes',
                      style: textTheme.bodySmall?.copyWith(color: const Color(0xFFB7B7C3)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _RadiusCard(
                  radiusKm: config.radiusKm,
                  onChanged: (v) => ref.read(alarmConfigProvider.notifier).setRadiusKm(v),
                ),
                const SizedBox(height: 18),
                Text(
                  'SOUND SELECTION',
                  style: textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF7A7A86),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                _SoundTile(
                  title: 'Morning Breeze',
                  icon: Icons.waves_rounded,
                  selected: config.soundId == 'morning_breeze',
                  onTap: () => ref.read(alarmConfigProvider.notifier).setSoundId('morning_breeze'),
                ),
                const SizedBox(height: 10),
                _SoundTile(
                  title: 'Train Chime',
                  icon: Icons.notifications_active_rounded,
                  selected: config.soundId == 'train_chime',
                  onTap: () => ref.read(alarmConfigProvider.notifier).setSoundId('train_chime'),
                ),
                const SizedBox(height: 10),
                _SoundTile(
                  title: 'Emergency Alert',
                  icon: Icons.report_rounded,
                  selected: config.soundId == 'emergency_alert',
                  onTap: () => ref.read(alarmConfigProvider.notifier).setSoundId('emergency_alert'),
                  danger: true,
                ),
                const SizedBox(height: 14),
                _ToggleCard(
                  title: 'Vibration',
                  subtitle: 'Haptic feedback on activation',
                  value: config.vibrationEnabled,
                  onChanged: (v) => ref.read(alarmConfigProvider.notifier).setVibration(v),
                ),
                const SizedBox(height: 12),
                _ToggleCard(
                  title: 'Volume Ramp-up',
                  subtitle: 'Gradually increase alarm volume',
                  value: config.volumeRampUpEnabled,
                  onChanged: (v) => ref.read(alarmConfigProvider.notifier).setRampUp(v),
                ),
                const SizedBox(height: 20),
                if (destination != null)
                  Text(
                    'Destination: ${destination.name}',
                    style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96)),
                  ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [AppColors.background, Color(0x000F0F0F)],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFFC8C9FF),
                        foregroundColor: const Color(0xFF0B0B0F),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      icon: const Icon(Icons.notifications_active_rounded),
                      onPressed: destination == null
                          ? null
                          : () {
                              ref.read(activeJourneyProvider.notifier).state = JourneyState(
                                    destination: destination,
                                    alarmConfig: config,
                                    etaMinutes: 18,
                                    remainingDistanceText: '3.4 miles remaining to ${destination.name}',
                                    gpsStatusText: 'GPS Stable',
                                    batteryPercent: 94,
                                    alarmArmed: true,
                                  );
                              context.go(AppRoutes.activeJourney);
                            },
                      label: Text(
                        'Confirm Alarm',
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
      child: const Icon(Icons.person, size: 14, color: Color(0xFFB7B7C3)),
    );
  }
}

class _RadiusCard extends StatelessWidget {
  const _RadiusCard({required this.radiusKm, required this.onChanged});

  final double radiusKm;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Wake-up Radius', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: const Color(0xFFB7B7C3))),
              ),
              Text(
                '${radiusKm.toStringAsFixed(1)} km',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900, color: const Color(0xFFBFC2FF)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFFC8C9FF),
              inactiveTrackColor: const Color(0xFF2A2A33),
              thumbColor: const Color(0xFFC8C9FF),
              overlayColor: const Color(0xFFC8C9FF).withOpacity(0.12),
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: radiusKm.clamp(0.5, 5.0),
              min: 0.5,
              max: 5.0,
              divisions: 9,
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PRECISION (0.5KM)',
                style: textTheme.labelSmall?.copyWith(color: const Color(0xFF6E6E7A), fontWeight: FontWeight.w900, letterSpacing: 0.6),
              ),
              Text(
                'BROAD (5.0KM)',
                style: textTheme.labelSmall?.copyWith(color: const Color(0xFF6E6E7A), fontWeight: FontWeight.w900, letterSpacing: 0.6),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Wake me before arrival at the target\ndestination.',
            style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96)),
          ),
        ],
      ),
    );
  }
}

class _SoundTile extends StatelessWidget {
  const _SoundTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.danger = false,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final border = selected ? const Color(0xFFC8C9FF) : const Color.fromRGBO(255, 255, 255, 0.06);
    final iconColor = danger ? const Color(0xFFFF6B6B) : const Color(0xFFB7B7C3);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
              if (selected)
                Container(
                  height: 20,
                  width: 20,
                  decoration: const BoxDecoration(color: Color(0xFFC8C9FF), shape: BoxShape.circle),
                  child: const Icon(Icons.check_rounded, size: 14, color: Color(0xFF0B0B0F)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleCard extends StatelessWidget {
  const _ToggleCard({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161616),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900, color: const Color(0xFFB7B7C3))),
                const SizedBox(height: 4),
                Text(subtitle, style: textTheme.bodySmall?.copyWith(color: const Color(0xFF8B8B96))),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFC8C9FF),
            inactiveThumbColor: const Color(0xFF8B8B96),
            inactiveTrackColor: const Color(0xFF2A2A33),
          ),
        ],
      ),
    );
  }
}


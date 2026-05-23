import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  var _busy = false;
  var _autoRequested = false;
  PermissionStatus? _notif;
  PermissionStatus? _locWhenInUse;
  PermissionStatus? _locAlways;
  bool? _locationServiceEnabled;

  @override
  void initState() {
    super.initState();
    _refresh();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || kIsWeb) return;
      if (_autoRequested) return;
      _autoRequested = true;
      await Future<void>.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      if (!_hasRequired) {
        await _requestAll();
      }
    });
  }

  Future<void> _refresh() async {
    if (kIsWeb) {
      if (!mounted) return;
      setState(() {
        _notif = PermissionStatus.granted;
        _locWhenInUse = PermissionStatus.granted;
        _locAlways = PermissionStatus.granted;
        _locationServiceEnabled = true;
      });
      return;
    }

    PermissionStatus notif;
    PermissionStatus locWhenInUse;
    PermissionStatus locAlways;
    bool serviceEnabled;

    try {
      notif = await Permission.notification.status;
    } catch (_) {
      notif = PermissionStatus.denied;
    }

    try {
      locWhenInUse = await Permission.locationWhenInUse.status;
    } catch (_) {
      locWhenInUse = PermissionStatus.denied;
    }

    try {
      locAlways = await Permission.locationAlways.status;
    } catch (_) {
      locAlways = PermissionStatus.denied;
    }

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
    } catch (_) {
      serviceEnabled = true;
    }

    if (!mounted) return;
    setState(() {
      _notif = notif;
      _locWhenInUse = locWhenInUse;
      _locAlways = locAlways;
      _locationServiceEnabled = serviceEnabled;
    });
  }

  bool get _hasRequired {
    if (kIsWeb) return true;
    final notifOk = (_notif ?? PermissionStatus.denied).isGranted;
    final locOk = (_locWhenInUse ?? PermissionStatus.denied).isGranted;
    final bgOk = (_locAlways ?? PermissionStatus.denied).isGranted;
    final servicesOk = _locationServiceEnabled ?? false;
    return notifOk && locOk && bgOk && servicesOk;
  }

  Future<void> _openAppSettings() async {
    if (kIsWeb) return;
    try {
      await openAppSettings();
    } catch (_) {}
  }

  Future<void> _requestAll() async {
    if (kIsWeb) {
      if (!mounted) return;
      context.go(AppRoutes.home);
      return;
    }
    setState(() => _busy = true);
    try {
      // 1) Notifications (Android 13+ and iOS).
      try {
        await Permission.notification.request();
      } catch (_) {}

      // 2) Foreground location.
      try {
        await Permission.locationWhenInUse.request();
      } catch (_) {}

      // 3) Background location.
      // iOS: locationAlways is a separate prompt; Android: required for background tracking.
      final whenInUseGranted = (await Permission.locationWhenInUse.status).isGranted;
      if (whenInUseGranted) {
        try {
          await Permission.locationAlways.request();
        } catch (_) {}
      }

      await _refresh();
      if (!mounted) return;
      if (_hasRequired) {
        context.go(AppRoutes.home);
      } else {
        final blocked = (_notif?.isPermanentlyDenied ?? false) ||
            (_locWhenInUse?.isPermanentlyDenied ?? false) ||
            (_locAlways?.isPermanentlyDenied ?? false);
        if (blocked && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Some permissions are blocked. Please enable them in Settings.'),
              action: SnackBarAction(label: 'Open Settings', onPressed: _openAppSettings),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openLocationSettings() async {
    if (kIsWeb) return;
    try {
      await Geolocator.openLocationSettings();
    } catch (_) {}
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canContinue = _hasRequired;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF0F0F0F),
                      Color(0xFF101014),
                      Color(0xFF0F0F0F),
                    ],
                  ),
                ),
              ),
            ),
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 132),
              children: [
                Row(
                  children: [
                    Text(
                      'Permissions',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _busy ? null : _refresh,
                      icon: const Icon(Icons.refresh_rounded),
                      tooltip: 'Refresh',
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.shield_moon_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Enable NexStop to protect your journey.',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.1,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'We only use permissions to monitor your route locally and trigger a precise wake-up alarm near your destination.',
                              style: textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _PermissionCard(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
                      ? 'Required on Android 13+ to show & play the alarm reliably.'
                      : 'Required to display alerts and play the wake-up alarm.',
                  status: _notif,
                  onRequest: (kIsWeb || _busy) ? null : () async => (await Permission.notification.request(), _refresh()),
                  onOpenSettings: _openAppSettings,
                ),
                const SizedBox(height: 12),
                _PermissionCard(
                  icon: Icons.my_location_outlined,
                  title: 'Location (While using the app)',
                  subtitle: 'Needed to calculate remaining distance and ETA in real time.',
                  status: _locWhenInUse,
                  onRequest: (kIsWeb || _busy) ? null : () async => (await Permission.locationWhenInUse.request(), _refresh()),
                  onOpenSettings: _openAppSettings,
                ),
                const SizedBox(height: 12),
                _PermissionCard(
                  icon: Icons.location_searching_outlined,
                  title: 'Background location',
                  subtitle: 'Allows NexStop to track your journey even when your phone is locked.',
                  status: _locAlways,
                  onRequest: (kIsWeb || _busy) ? null : () async => (await Permission.locationAlways.request(), _refresh()),
                  onOpenSettings: _openAppSettings,
                ),
                const SizedBox(height: 12),
                _ServiceCard(
                  enabled: _locationServiceEnabled,
                  onOpenSettings: (kIsWeb || _busy) ? null : _openLocationSettings,
                ),
                const SizedBox(height: 14),
                Text(
                  'Tip: If a permission is blocked, open Settings and enable it manually.',
                  style: textTheme.bodySmall?.copyWith(color: AppColors.outline),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [AppColors.background, Color(0x000F0F0F)],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: AppColors.primaryContainer,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          onPressed: _busy
                              ? null
                              : () async {
                                  if (canContinue) {
                                    context.go(AppRoutes.home);
                                  } else {
                                    await _requestAll();
                                  }
                                },
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: _busy
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : Text(
                                    canContinue ? 'Continue' : 'Grant permissions',
                                    key: ValueKey(canContinue),
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFFFAF7FF),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'You can change these anytime in system settings.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(color: AppColors.outline),
                      ),
                    ],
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

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onRequest,
    required this.onOpenSettings,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final PermissionStatus? status;
  final VoidCallback? onRequest;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final effectiveStatus = status;
    final statusText = switch (effectiveStatus) {
      PermissionStatus.granted => 'Granted',
      PermissionStatus.limited => 'Limited',
      PermissionStatus.denied => 'Not granted',
      PermissionStatus.restricted => 'Restricted',
      PermissionStatus.permanentlyDenied => 'Blocked in settings',
      PermissionStatus.provisional => 'Provisional',
      _ => 'Checking…',
    };
    final statusColor = (effectiveStatus?.isGranted ?? false)
        ? AppColors.tertiary
        : AppColors.outline;

    final blocked = effectiveStatus?.isPermanentlyDenied ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  statusText,
                  style: textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(subtitle,
              style: textTheme.bodyMedium
                  ?.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: blocked
                ? TextButton(
                    onPressed: onOpenSettings,
                    child: const Text('Open Settings'),
                  )
                : TextButton(
                    onPressed: onRequest,
                    child: const Text('Request'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.enabled, required this.onOpenSettings});

  final bool? enabled;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isEnabled = enabled ?? false;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.06)),
      ),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                const Icon(Icons.settings_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Location services',
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  isEnabled
                      ? 'Enabled'
                      : 'Turn on GPS/location services to continue.',
                  style: textTheme.bodyMedium
                      ?.copyWith(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: isEnabled ? null : onOpenSettings,
            child: const Text('Open'),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/home_screen.dart';
import '../../features/destination_search/presentation/destination_search_screen.dart';
import '../../features/alarm_configuration/presentation/alarm_configuration_screen.dart';
import '../../features/journey_tracking/presentation/active_journey_tracking_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/permissions/presentation/permissions_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../storage/shared_prefs_provider.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.permissions,
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.destinationSearch,
        builder: (context, state) => const DestinationSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.alarmConfiguration,
        builder: (context, state) => const AlarmConfigurationScreen(),
      ),
      GoRoute(
        path: AppRoutes.activeJourney,
        builder: (context, state) => const ActiveJourneyTrackingScreen(),
      ),
    ],
    redirect: (context, state) {
      final onboardingSeen = prefs.getBool('onboarding_seen') ?? false;
      final isSplash = state.matchedLocation == AppRoutes.splash;
      if (isSplash) return null;

      // If onboarding not seen, always force onboarding (except while on splash).
      if (!onboardingSeen && state.matchedLocation != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      return null;
    },
  );
});

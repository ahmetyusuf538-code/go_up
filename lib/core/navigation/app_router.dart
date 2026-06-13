import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/viewmodels/auth_notifier.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/program_generation/presentation/screens/workout_day_screen.dart';
import '../../features/exercise_library/presentation/screens/exercise_detail_screen.dart';
import '../../features/progress/presentation/screens/add_measurement_screen.dart';
import '../../features/workout/presentation/screens/active_workout_screen.dart';
import '../../features/workout/presentation/screens/workout_summary_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/widgets/app_scaffold_shell.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = authState.status == AuthStatus.loggedIn;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isOnboarding = state.matchedLocation == '/onboarding';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/main';
      if (isLoggedIn && isOnboarding) return null;
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, _) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/main',
        builder: (_, _) => MainShell(key: MainShell.shellKey),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/program/day/:id',
        builder: (_, state) =>
            WorkoutDayScreen(dayId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/exercises/:id',
        builder: (_, state) =>
            ExerciseDetailScreen(exerciseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/progress/add',
        builder: (_, _) => const AddMeasurementScreen(),
      ),
      GoRoute(
        path: '/workout/session/:id',
        builder: (_, state) =>
            ActiveWorkoutScreen(sessionId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/workout/summary/:id',
        builder: (_, state) =>
            WorkoutSummaryScreen(sessionId: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const SettingsScreen(),
      ),
    ],
  );
});

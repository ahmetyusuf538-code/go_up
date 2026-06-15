import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/profile/presentation/screens/profile_edit_screen.dart';
import 'features/program_generation/presentation/screens/workout_day_screen.dart';
import 'features/exercise_library/presentation/screens/exercise_detail_screen.dart';
import 'features/progress/presentation/screens/add_measurement_screen.dart';
import 'features/workout/presentation/screens/active_workout_screen.dart';
import 'features/workout/presentation/screens/workout_summary_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/debug/presentation/screens/program_debug_screen.dart';
import 'shared/widgets/app_scaffold_shell.dart';
import 'features/auth/presentation/viewmodels/auth_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: GoUpApp()));
}

class GoUpApp extends ConsumerWidget {
  const GoUpApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Go Up',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  ref.watch(authProvider);
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      GoRoute(path: '/main', builder: (_, _) => MainShell(key: MainShell.shellKey)),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
      GoRoute(path: '/profile/edit', builder: (_, _) => const ProfileEditScreen()),
      GoRoute(path: '/program/day/:id', builder: (_, s) =>
        WorkoutDayScreen(dayId: int.parse(s.pathParameters['id']!))),
      GoRoute(path: '/exercises/:id', builder: (_, s) =>
        ExerciseDetailScreen(exerciseId: s.pathParameters['id']!)),
      GoRoute(path: '/progress/add', builder: (_, _) => const AddMeasurementScreen()),
      GoRoute(path: '/workout/session/:id', builder: (_, s) =>
        ActiveWorkoutScreen(sessionId: int.parse(s.pathParameters['id']!))),
      GoRoute(path: '/workout/summary/:id', builder: (_, s) =>
        WorkoutSummaryScreen(sessionId: int.parse(s.pathParameters['id']!))),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/debug/program', builder: (_, _) => const ProgramDebugScreen()),
    ],
  );
});

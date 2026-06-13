import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/auth/auth_service.dart';
import 'features/splash/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/viewmodels/auth_notifier.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDummyKeyReplaceWithYourOwn',
      appId: '1:123456789:web:abcdef',
      messagingSenderId: '123456789',
      projectId: 'go-up-app',
    ),
  ).catchError((_) {
    // Firebase setup tamamlanana kadar local modda calisir
  });
  runApp(const ProviderScope(child: GoUpApp()));
}

class GoUpApp extends StatelessWidget {
  const GoUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Go Up',
      debugShowCheckedModeBanner: false,
      home: const _AppBootstrap(),
    );
  }
}

class _AppBootstrap extends ConsumerStatefulWidget {
  const _AppBootstrap();

  @override
  ConsumerState<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends ConsumerState<_AppBootstrap> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await AuthService().init();
      if (mounted) {
        ref.read(authProvider.notifier);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return switch (authState.status) {
      AuthStatus.unknown => const SplashScreen(),
      AuthStatus.loggedOut => _buildLoggedOut(),
      AuthStatus.loggedIn => _buildLoggedIn(),
    };
  }

  Widget _buildLoggedOut() {
    return MaterialApp.router(
      title: 'Go Up',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.authRouter(),
      theme: ThemeData(useMaterial3: true),
    );
  }

  Widget _buildLoggedIn() {
    return MaterialApp.router(
      title: 'Go Up',
      debugShowCheckedModeBanner: false,
      routerConfig: AppRouter.mainRouter(),
      theme: ThemeData(useMaterial3: true),
    );
  }
}

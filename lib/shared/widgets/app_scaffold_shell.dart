import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/program_generation/presentation/screens/program_screen.dart';
import '../../features/exercise_library/presentation/screens/exercise_library_screen.dart';
import '../../features/progress/presentation/screens/progress_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  static void switchTab(int index) {
    shellKey.currentState?._switchTo(index);
  }

  static final shellKey = GlobalKey<_MainShellState>();

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  DateTime? _lastBackPress;

  void _switchTo(int index) {
    if (index != _currentIndex) {
      setState(() => _currentIndex = index);
    }
  }

  static const _titles = [
    'Go Up',
    'Program',
    'Egzersiz Kutuphanesi',
    'Ilerleme',
  ];

  static const _tabs = <Widget>[
    HomeScreen(),
    ProgramScreen(),
    ExerciseLibraryScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          final now = DateTime.now();
          if (_lastBackPress == null ||
              now.difference(_lastBackPress!) > const Duration(seconds: 2)) {
            _lastBackPress = now;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Cikmak icin tekrar geri tusuna basin'),
                duration: Duration(seconds: 2),
              ),
            );
          } else {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_titles[_currentIndex])),
        body: IndexedStack(
          index: _currentIndex,
          children: _tabs,
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _currentIndex,
          onTap: (i) {
            if (i == 4) {
              context.push('/settings');
              return;
            }
            setState(() => _currentIndex = i);
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Ana Sayfa'),
            BottomNavigationBarItem(icon: Icon(Icons.fitness_center), label: 'Program'),
            BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Egzersizler'),
            BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Ilerleme'),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ayarlar'),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'providers/drill_provider.dart';
import 'screens/drill_list_screen.dart';
import 'screens/saved_settings_screen.dart';
import 'services/drill_repository.dart';

/// Hive box names required by GymBench.
const String drillsCacheBoxName = 'drills_cache';
const String savedRoutineBoxName = 'saved_routine';
const String settingsBoxName = 'settings';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final Box<dynamic> drillsCacheBox =
      await Hive.openBox<dynamic>(drillsCacheBoxName);
  final Box<dynamic> savedRoutineBox =
      await Hive.openBox<dynamic>(savedRoutineBoxName);
  final Box<dynamic> settingsBox = await Hive.openBox<dynamic>(settingsBoxName);

  final DrillRepository repository = DrillRepository(cacheBox: drillsCacheBox);

  runApp(
    ChangeNotifierProvider<DrillProvider>(
      create: (_) => DrillProvider(
        repository: repository,
        savedRoutineBox: savedRoutineBox,
        settingsBox: settingsBox,
      )..loadDrills(),
      child: const GymBenchApp(),
    ),
  );
}

/// Root Material 3 application widget for GymBench.
class GymBenchApp extends StatelessWidget {
  const GymBenchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymBench',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF66BB6A),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const _HomeShell(),
    );
  }
}

/// Bottom [NavigationBar] shell switching between "Drills" and "Saved & Settings".
class _HomeShell extends StatefulWidget {
  const _HomeShell();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    DrillListScreen(),
    SavedSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center_rounded),
            label: 'Drills',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Saved & Settings',
          ),
        ],
      ),
    );
  }
}

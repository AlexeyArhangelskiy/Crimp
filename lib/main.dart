import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/preset.dart';
import 'models/workout_config.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Register generated TypeAdapters (created by build_runner).
  Hive.registerAdapter(WorkoutConfigAdapter());
  Hive.registerAdapter(PresetAdapter());

  await Hive.openBox<Preset>('presets');

  runApp(
    const ProviderScope(child: CrimpApp()),
  );
}

class CrimpApp extends StatelessWidget {
  const CrimpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crimp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

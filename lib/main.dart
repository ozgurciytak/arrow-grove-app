import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/menu_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);
  runApp(const ArrowGroveApp());
}

class ArrowGroveApp extends StatelessWidget {
  const ArrowGroveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Arrow Grove: Ok Bahçesi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6FAE6A),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1F2A24),
      ),
      home: const MenuScreen(),
    );
  }
}

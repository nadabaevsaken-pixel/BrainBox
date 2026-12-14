import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth.dart';
import 'services/auth_service.dart';
import 'services/store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AuthService.ready = true;
  } catch (e) {
    // Firebase әлі бапталмаса да интерфейс ашылады (қонақ режимі).
    debugPrint('Firebase іске қосылмады: $e');
  }
  await ChatStore.i.load();
  runApp(const BrainBoxApp());
}

class BrainBoxApp extends StatelessWidget {
  const BrainBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BrainBox',
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      // Веб нұсқада экран телефон ені секілді тар болып, ортада тұрады.
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFE6EBE4),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ClipRect(child: child),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';           // ADDED
import 'firebase_options.dart';                              // ADDED
import 'screens/main_screen.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ADDED: Initialize Firebase using the generated options.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());                                     // CHANGED: const
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});                                  // CHANGED: const + key

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bulk in a Bowl',
      theme: AppTheme.lightTheme,
      home: MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

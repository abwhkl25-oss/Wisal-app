
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;

  try {
    await Firebase.initializeApp();
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(WisalApp(firebaseReady: firebaseReady));
}

class WisalApp extends StatelessWidget {
  final bool firebaseReady;

  const WisalApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'وصال WISAL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E70),
        fontFamily: 'Roboto',
      ),
      home: firebaseReady
          ? const LoginScreen()
          : const Scaffold(
              body: Center(
                child: Text(
                  'وصال WISAL\nيرجى إعداد Firebase أولاً',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
    );
  }
}

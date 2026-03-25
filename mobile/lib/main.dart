import 'package:flutter/material.dart';
import 'package:mobile/screens/verification_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Devlet Onay',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE53935)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const VerificationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

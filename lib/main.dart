import 'package:flutter/material.dart';

import 'home_screen.dart';

void main() {
  runApp(const PadelTrainerApp());
}

class PadelTrainerApp extends StatelessWidget {
  const PadelTrainerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Padel Vision & Reaction Trainer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

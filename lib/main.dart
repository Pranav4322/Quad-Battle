import 'package:flutter/material.dart';

void main() {
  runApp(const QuadBattleApp());
}

class QuadBattleApp extends StatelessWidget {
  const QuadBattleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quad Battle',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Quad Battle'),
        ),
      ),
    );
  }
}

import 'package:anagrgame/views/main_page.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart'; // for simple sound feedback

void main() {
  runApp(const AnagGameApp());
}

class AnagGameApp extends StatelessWidget {
  const AnagGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AnagGame',
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.orange,
        scaffoldBackgroundColor: const Color(0xFF121212),
      ),
      home: const GameScreen(),
    );
  }
}
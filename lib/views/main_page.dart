import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';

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

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  String word = "POULE";
  String correctAnswer = "LOUPE";

  List<String> selectedLetters = [];

  int timeLeft = 30;
  int score = 0;
  Timer? timer;

  void startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (timeLeft == 0) {
        t.cancel();
        showResult(false);
      } else {
        setState(() {
          timeLeft--;
        });
      }
    });
  }

  void onLetterTap(String letter, int index) {
    setState(() {
      selectedLetters.add(letter);
    });

    checkAnswer();
  }

  void removeLastLetter() {
    if (selectedLetters.isNotEmpty) {
      setState(() {
        selectedLetters.removeLast();
      });
    }
  }

  void checkAnswer() {
    String userAnswer = selectedLetters.join();

    if (userAnswer.length == word.length) {
      if (userAnswer == correctAnswer) {
        SystemSound.play(SystemSoundType.click);
        HapticFeedback.lightImpact();
        timer?.cancel();
        score++;
        showResult(true);
      } else {
        SystemSound.play(SystemSoundType.alert);
        HapticFeedback.vibrate();
        showResult(false);
      }
    }
  }

  void showResult(bool success) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(success ? "Correct 🎉" : "Wrong ❌",
            style: const TextStyle(color: Colors.orange)),
        content: Text(
          success ? "Good job!" : "Correct answer: $correctAnswer",
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              resetGame();
            },
            child: const Text("Next", style: TextStyle(color: Colors.orange)),
          )
        ],
      ),
    );
  }

  void resetGame() {
    setState(() {
      selectedLetters.clear();
      timeLeft = 30;

      if (word == "POULE") {
        word = "AMIS";
        correctAnswer = "MAIS";
      } else {
        word = "POULE";
        correctAnswer = "LOUPE";
      }
    });

    startTimer();
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0D0D0D), Color(0xFF1E1E1E)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // TOP BAR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("⏱ $timeLeft s",
                        style: const TextStyle(fontSize: 18, color: Colors.orange)),
                    Text("Score: $score",
                        style: const TextStyle(fontSize: 18, color: Colors.orange)),
                  ],
                ),

                const SizedBox(height: 40),

                // WORD CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFA500), Color(0xFFFF8C00)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text("Tap letters to form the word",
                          style: TextStyle(color: Colors.black54)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        children: List.generate(word.length, (index) {
                          return GestureDetector(
                            onTap: () => onLetterTap(word[index], index),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                word[index],
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange,
                                ),
                              ),
                            ),
                          );
                        }),
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // ANSWER CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      const Text("Your Answer",
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        children: selectedLetters
                            .map((l) => Chip(
                          label: Text(l),
                          backgroundColor: Colors.orange,
                          labelStyle: const TextStyle(color: Colors.black),
                        ))
                            .toList(),
                      ),
                      const SizedBox(height: 10),
                      IconButton(
                        onPressed: removeLastLetter,
                        icon: const Icon(Icons.backspace, color: Colors.orange),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

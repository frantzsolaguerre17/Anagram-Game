import 'dart:async';
import 'dart:convert';
import 'package:anagrgame/models/player_model.dart';
import 'package:anagrgame/services/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------
  // COULEURS / THEME
  // ---------------------------------------------------------------------
  static const Color bgTop = Color(0xff0B0B0F);
  static const Color bgBottom = Color(0xff1C1C24);
  static const Color accent = Color(0xffFF9F1C);
  static const Color accentDark = Color(0xffE07C00);
  static const Color cardColor = Color(0xff23232C);
  static const Color success = Color(0xff2ECC71);
  static const Color danger = Color(0xffFF5252);
  final player = Hive.box<PlayerModel>("player_box",).getAt(0)!;


  List<Map<String, String>> levels = [];

  int level = 0;
  int score = 0;
  int lives = 3;
  int timeLeft = 30;
  int totalTime = 30; // durée totale du niveau en cours, utilisée pour la barre de progression
  Timer? timer;

  List<String> selectedLetters = [];

  // Feedback visuel léger (ne change pas la logique du jeu)
  bool shakeError = false;
  bool successFlash = false;

  String get word => levels[level]["letters"]!;
  String get answer => levels[level]["answer"]!;
  String get definition =>
      levels[level]["definition"] ?? "Définition non disponible.";

  // ---------------------------------------------------------------------
  // DURÉE SELON LA LONGUEUR DU MOT
  //   3-4 lettres  -> 30 secondes
  //   5-6 lettres  -> 90 secondes (1 min 30)
  //   7+ lettres   -> 180 secondes (3 min)
  // ---------------------------------------------------------------------
  int get levelDuration {
    final int len = answer.length;

    if (len <= 4) {
      return 30;
    } else if (len <= 6) {
      return 90;
    } else {
      return 180;
    }
  }

  // Formate le temps restant : "45s" en dessous d'une minute,
  // "1:30" / "3:00" à partir d'une minute.
  String get formattedTimeLeft {
    if (timeLeft < 60) {
      return "${timeLeft} secondes";
    }

    final int minutes = timeLeft ~/ 60;
    final int seconds = timeLeft % 60;
    final String secondsStr = seconds.toString().padLeft(2, '0');

    return "$minutes:$secondsStr secondes";
  }

  @override
  void initState() {
    super.initState();
    //AudioService.playGameMusic();

    loadWords();
  }

  // ---------------------------------------------------------------------
  // LOGIQUE DE JEU
  // ---------------------------------------------------------------------
  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft <= 0) {
        timer.cancel();
        wrongAnswer();
      } else {
        setState(() {
          timeLeft--;
        });
      }
    });
  }

  Future<void> loadWords() async {
    final String jsonString =
    await rootBundle.loadString('assets/words.json');

    final List<dynamic> jsonData = json.decode(jsonString);

    setState(() {
      levels = jsonData
          .map((word) => Map<String, String>.from(word))
          .toList();

      // Mélange les mots aléatoirement
      levels.shuffle();

      // Adapte le temps disponible à la longueur du premier mot
      totalTime = levelDuration;
      timeLeft = totalTime;
    });

    startTimer();
  }


  void selectLetter(String letter) {
    if (selectedLetters.length >= answer.length) return;

    HapticFeedback.lightImpact();

    setState(() {
      selectedLetters.add(letter);
    });

    checkAnswer();
  }


  void removeLetter() {
    if (selectedLetters.isNotEmpty) {
      setState(() {
        selectedLetters.removeLast();
      });
    }
  }


  void checkAnswer() {
    String result = selectedLetters.join();

    if (result.length == answer.length) {
      if (result == answer) {
        timer?.cancel();

        score += 10;

        HapticFeedback.mediumImpact();

        setState(() {
          successFlash = true;
        });

        Future.delayed(const Duration(milliseconds: 450), () {
          if (!mounted) return;

          setState(() {
            successFlash = false;
          });

          showMessage("🎉 Bravo", "+10 points", wordDefinition: definition);
        });
      } else {
        wrongAnswer();
      }
    }
  }

  void wrongAnswer() {
    lives--;

    HapticFeedback.heavyImpact();

    setState(() {
      shakeError = true;
      selectedLetters.clear();
    });

    Future.delayed(const Duration(milliseconds: 550), () {
      if (!mounted) return;

      setState(() {
        shakeError = false;

      });



      /*if (lives <= 0) {
        showGameOver();
      } else {*/
      showMessage(
          "❌ Raté", "Essaie encore !");
      // }
    });
  }

  void nextLevel() {
    Navigator.pop(context);

    setState(() {
      selectedLetters.clear();

      if (level < levels.length - 1) {
        level++;
      } else {
        level = 0;
      }

      // Le temps s'adapte à la longueur du nouveau mot
      totalTime = levelDuration;
      timeLeft = totalTime;
    });

    startTimer();
  }

  // ---------------------------------------------------------------------
  // DIALOGUES
  // ---------------------------------------------------------------------
  void showMessage(String title, String text, {String? wordDefinition}) {
    final bool isSuccess = title.contains("Bravo");

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: (isSuccess ? success : danger).withOpacity(.4),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: (isSuccess ? success : danger).withOpacity(.25),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (isSuccess ? success : danger).withOpacity(.15),
                ),
                child: Center(
                  child: Text(
                    title.split(" ").first,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title.substring(title.indexOf(" ") + 1),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .3,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(.7),
                  fontSize: 15,
                ),
              ),
              if (wordDefinition != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(.08)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.menu_book_rounded,
                              color: accent, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            answer,
                            style: const TextStyle(
                              color: accent,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        wordDefinition,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Colors.white.withOpacity(.75),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if(isSuccess){
                      nextLevel();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    isSuccess
                        ? "CONTINUER"
                        : "RÉESSAYER",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showGameOver() async{
    timer?.cancel();

    await savePlayerScore();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: danger.withOpacity(.4), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: danger.withOpacity(.3),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("💀", style: TextStyle(fontSize: 48)),
              const SizedBox(height: 12),
              const Text(
                "Game Over",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Score final : $score",
                style: TextStyle(
                  color: accent,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);

                    setState(() {
                      level = 0;
                      score = 0;
                      lives = 3;
                      selectedLetters.clear();
                      levels.shuffle();

                      // Recalcule la durée pour le mot de départ
                      totalTime = levelDuration;
                      timeLeft = totalTime;
                    });

                    startTimer();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "REJOUER",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void hint() {
    showMessage("💡 Indice", "Le mot commence par : ${answer[0]}");
  }


  Future<void>savePlayerScore() async{
    final player = Hive.box<PlayerModel>("player_box").getAt(0);

    if (player == null) return;

    player.score = score;

    if(score > player.bestScore){
      player.bestScore = score;
    }

    await player.save();

  }


  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {

    if (levels.isEmpty) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accent,
        foregroundColor: Colors.black,
        elevation: 6,
        onPressed: hint,
        icon: const Icon(Icons.lightbulb_rounded),
        label: const Text(
          "Indice",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: [
                // ---------------- HEADER ----------------
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withOpacity(.06)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statChip(
                        // icon: Icons.flag_rounded,
                        label: "🚩 Niveau ${level + 1}",
                        color: accent,
                      ),

                      _statChip(
                        // icon: Icons
                          label: "🏆 ${player.bestScore}",
                          color: Colors.green
                      ),

                      _statChip(
                        // icon: Icons.star_rounded,
                        label: "⭐ $score",
                        color: Colors.amber,
                      ),
                      _statChip(
                        // icon: Icons.favorite_rounded,
                        label: "❤️ $lives",
                        color: danger,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // ---------------- TIMER ----------------
                Row(
                  children: [
                    Icon(Icons.timer_rounded,
                        color: Colors.white.withOpacity(.6), size: 18),
                    const SizedBox(width: 6),
                    Text(
                      formattedTimeLeft,
                      style: TextStyle(
                        color: Colors.white.withOpacity(.75),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: timeLeft / totalTime),
                    duration: const Duration(milliseconds: 400),
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 10,
                      color: timeLeft <= 10 ? danger : accent,
                      backgroundColor: Colors.white.withOpacity(.08),
                    ),
                  ),
                ),

                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 30),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: shakeError
                                ? danger.withOpacity(.45)
                                : successFlash
                                ? success.withOpacity(.45)
                                : Colors.white.withOpacity(.08),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.28),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ---------------- LETTRES DISPONIBLES ----------------
                            _sectionLabel(
                              icon: Icons.shuffle_rounded,
                              label: "Mot mélangé",
                            ),
                            const SizedBox(height: 20),

                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: word.split("").map((letter) {
                                return GestureDetector(
                                  onTap: () => selectLetter(letter),
                                  child: AnimatedContainer(
                                    duration:
                                    const Duration(milliseconds: 150),
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                      BorderRadius.circular(12),
                                      color: Colors.white.withOpacity(.03),
                                      border: Border.all(
                                        color: accent.withOpacity(.55),
                                        width: 1.3,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        letter,
                                        style: TextStyle(
                                          color: accent,
                                          fontSize: 21,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 28),

                            // ---------------- SÉPARATEUR ----------------
                            Container(
                              height: 1,
                              width: double.infinity,
                              color: Colors.white.withOpacity(.08),
                            ),

                            const SizedBox(height: 28),

                            // ---------------- RÉPONSE ----------------
                            _sectionLabel(
                              icon: Icons.edit_note_rounded,
                              label: "Trouvez l'autre mot",
                            ),
                            const SizedBox(height: 20),

                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children:
                              List.generate(answer.length, (index) {
                                final bool filled =
                                    index < selectedLetters.length;
                                return AnimatedContainer(
                                  duration:
                                  const Duration(milliseconds: 150),
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: shakeError
                                        ? danger.withOpacity(.16)
                                        : successFlash
                                        ? success.withOpacity(.16)
                                        : (filled
                                        ? accent.withOpacity(.12)
                                        : Colors.transparent),
                                    border: Border.all(
                                      color: shakeError
                                          ? danger
                                          : successFlash
                                          ? success
                                          : (filled
                                          ? accent
                                          : Colors.white
                                          .withOpacity(.22)),
                                      width: (shakeError ||
                                          successFlash ||
                                          filled)
                                          ? 1.4
                                          : 1,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      filled ? selectedLetters[index] : "",
                                      style: TextStyle(
                                        color: shakeError
                                            ? danger
                                            : successFlash
                                            ? success
                                            : Colors.white,
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ---------------- EFFACER ----------------
                Material(
                  color: Colors.white.withOpacity(.05),
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: removeLetter,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.backspace_rounded,
                              color: accent, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            "Effacer",
                            style: TextStyle(
                              color: Colors.white.withOpacity(.8),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel({required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Colors.white.withOpacity(.35)),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: Colors.white.withOpacity(.4),
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _statChip({
    // required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}
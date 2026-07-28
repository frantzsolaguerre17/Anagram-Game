import 'package:anagrgame/models/player_model.dart';
import 'package:anagrgame/views/home.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class UsernameScreen extends StatefulWidget {
  const UsernameScreen({super.key});

  @override
  State<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends State<UsernameScreen> {
  static const Color bgTop = Color(0xff0B0B0F);
  static const Color bgBottom = Color(0xff1C1C24);
  static const Color accent = Color(0xffFF9F1C);
  static const Color cardColor = Color(0xff23232C);

  final controller = TextEditingController();

  bool isSaving = false;
  String? errorText;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> saveUsername() async {
    final username = controller.text.trim();

    if (username.isEmpty) {
      setState(() {
        errorText = "Merci de choisir un pseudo.";
      });
      return;
    }

    setState(() {
      isSaving = true;
      errorText = null;
    });

    final player = Hive.box<PlayerModel>("player_box").getAt(0)!;

    player.username = username;

    await player.save();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [bgTop, bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---------------- ICÔNE ----------------
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withOpacity(.12),
                      border: Border.all(
                        color: accent.withOpacity(.4),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: accent,
                      size: 40,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ---------------- TITRE ----------------
                  const Text(
                    "Choisissez un pseudo",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Il sera affiché sur votre profil et vos scores.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(.5),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 36),

                  // ---------------- CHAMP TEXTE ----------------
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: errorText != null
                            ? Colors.redAccent.withOpacity(.6)
                            : Colors.white.withOpacity(.08),
                        width: 1.2,
                      ),
                    ),
                    child: TextField(
                      controller: controller,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        if (errorText != null) {
                          setState(() => errorText = null);
                        }
                      },
                      onSubmitted: (_) => saveUsername(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 18,
                          horizontal: 16,
                        ),
                        hintText: "Votre pseudo",
                        hintStyle: TextStyle(
                          color: Colors.white.withOpacity(.3),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),

                  if (errorText != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: Colors.redAccent, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          errorText!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),

                  // ---------------- BOUTON ----------------
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveUsername,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        disabledBackgroundColor: accent.withOpacity(.4),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: isSaving
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.black,
                        ),
                      )
                          : const Text(
                        "COMMENCER",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          letterSpacing: .5,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
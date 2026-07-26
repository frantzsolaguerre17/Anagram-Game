import 'dart:convert';
import 'package:anagrgame/models/word_model.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';

/// Nom de la box Hive contenant les mots.
const String wordsBoxName = 'words';

/// À appeler une seule fois au démarrage de l'app (après Hive.initFlutter()
/// et l'enregistrement des adapters), typiquement dans main().
///
/// Si la box est vide, charge assets/words.json et insère les 100 mots.
/// Si elle contient déjà des mots, ne fait rien (évite les doublons à
/// chaque redémarrage de l'app).
Future<void> seedWordsIfEmpty() async {
  final box = await Hive.openBox<WordModel>(wordsBoxName);

  if (box.isNotEmpty) {
    return; // déjà rempli, on ne réinsère pas
  }

  final String jsonString =
  await rootBundle.loadString('assets/words.json');

  final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;

  final List<WordModel> words = jsonList.map((item) {
    final map = item as Map<String, dynamic>;
    return WordModel(
      letters: map['letters'] as String,
      answer: map['answer'] as String,
      definition: map['definition'] as String,
      difficulty: map['difficulty'] as String,
      completed: false,
    );
  }).toList();

  await box.addAll(words);
}
import 'package:hive/hive.dart';

part 'word_model.g.dart';

@HiveType(typeId: 0)
class WordModel extends HiveObject {
  @HiveField(0)
  String letters;

  @HiveField(1)
  String answer;

  @HiveField(2)
  String definition;

  @HiveField(3)
  String difficulty;

  @HiveField(4)
  bool completed;

  //Constructeur
  WordModel({
    required this.letters,
    required this.answer,
    required this.definition,
    required this.difficulty,
    this.completed = false,
  });
}
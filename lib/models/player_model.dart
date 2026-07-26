import 'package:hive/hive.dart';
part 'player_model.g.dart';

@HiveType(typeId: 1)
class PlayerModel extends HiveObject {
  @HiveField(0)
  String username;

  @HiveField(1)
  int score;

  @HiveField(2)
  int coins;

  @HiveField(3)
  int level;

  @HiveField(4)
  int bestScore;

  PlayerModel({
    required this.username,
    required this.score,
    required this.coins,
    required this.level,
    required this.bestScore,
  });
}
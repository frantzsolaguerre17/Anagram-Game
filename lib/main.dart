import 'package:anagrgame/data/seed_words.dart';
import 'package:anagrgame/models/player_model.dart';
import 'package:anagrgame/models/word_model.dart';
import 'package:anagrgame/views/game_screen.dart';
import 'package:anagrgame/views/home.dart';
import 'package:anagrgame/views/user_name_screen.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';

Future<void> main() async {

  //nitialiser Flutter
  WidgetsFlutterBinding.ensureInitialized();

  //Démarrer Hive, Cela crée l'environnement Hive.
  //Sans ça, Hive ne fonctionne pas
  await Hive.initFlutter();

  Hive.registerAdapter(
   WordModelAdapter()
  );

  Hive.registerAdapter(
    PlayerModelAdapter()
  );

  await Hive.openBox<WordModel>("words_box");

  await Hive.openBox<PlayerModel>("player_box");

  final playerBox = Hive.box<PlayerModel>("player_box");


  if(playerBox.isEmpty){
    playerBox.add(
    PlayerModel(
        username: "",
        score: 0,
        coins: 0,
        level: 1,
        bestScore: 0
    )
    );
  }

  await seedWordsIfEmpty();

  runApp(const AnagGameApp());
}


class AnagGameApp extends StatelessWidget {

  const AnagGameApp({super.key});


  @override
  Widget build(BuildContext context) {
    final player = Hive.box<PlayerModel>("player_box").getAt(0)!;

    return MaterialApp(

      debugShowCheckedModeBanner:false,

      title:"AnagGame",


      theme:ThemeData.dark(),



      home: player.username.isEmpty
            ? const UsernameScreen()
            : const HomeScreen(),

      initialRoute:"/",


     /* routes:{

        "/":
            (context)=>const HomeScreen(),

        "/game":
            (context)=>const GameScreen(),

      },*/

    );


  }

}
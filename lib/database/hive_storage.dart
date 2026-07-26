import 'package:hive/hive.dart';


class HiveStorage {


  static late Box box;



  static Future init() async {

    box = await Hive.openBox("anagGame");

  }


  // SCORE
  static int getScore(){

    return box.get(
        "score",
        defaultValue:0
    );

  }



  static Future saveScore(int score) async{

    await box.put(
        "score",
        score
    );

  }






  // NIVEAU


  static int getLevel(){

    return box.get(
        "level",
        defaultValue:0
    );

  }




  static Future saveLevel(int level) async{

    await box.put(
        "level",
        level
    );

  }






  // VIES


  static int getLives(){

    return box.get(
        "lives",
        defaultValue:3
    );

  }





  static Future saveLives(int lives) async{

    await box.put(
        "lives",
        lives
    );

  }





  // RESET


  static Future clear() async{

    await box.clear();

  }


}
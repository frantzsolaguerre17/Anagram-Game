
import 'package:audioplayers/audioplayers.dart';

class AudioService {


  static final AudioPlayer player =
  AudioPlayer();



  static Future playHomeMusic() async {


    await player.setReleaseMode(
        ReleaseMode.loop
    );


    await player.play(

        AssetSource(
            "sounds/home_music.mp3"
        )

    );


  }



  static Future playGameMusic() async {


    await player.stop();


    await player.play(

        AssetSource(
            "sounds/game_music.mp3"
        )

    );


  }



  static Future stop() async {

    await player.stop();

  }


}
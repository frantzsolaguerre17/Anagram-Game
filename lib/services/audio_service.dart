import 'package:audioplayers/audioplayers.dart';

class AudioService {

  // Musique de fond
  static final AudioPlayer musicPlayer = AudioPlayer();

  // Effets sonores
  static final AudioPlayer effectPlayer = AudioPlayer();


  static Future playHomeMusic() async {

    await musicPlayer.setReleaseMode(
      ReleaseMode.loop,
    );

    await musicPlayer.play(
      AssetSource(
        "sounds/sound2.mp3",
      ),
    );
  }


  static Future playGameMusic() async {

    await musicPlayer.stop();

    await musicPlayer.setReleaseMode(
      ReleaseMode.loop,
    );

    await musicPlayer.play(
      AssetSource(
        "sounds/sound1.wav",
      ),
    );
  }


  // NOUVEAU : jouer un effet sonore
  static Future playEffect(String sound) async {

    await effectPlayer.play(
      AssetSource(
        "sounds/$sound.mp3",
      ),
    );

  }


  static Future stop() async {

    await musicPlayer.stop();

  }

}
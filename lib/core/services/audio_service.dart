import 'package:just_audio/just_audio.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  bool _enabled = true;

  void setEnabled(bool value) => _enabled = value;

  Future<void> play(String assetPath) async {
    if (!_enabled) return;
    try {
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (_) {}
  }

  Future<void> playPlace() async => play('assets/sounds/place.wav');
  Future<void> playRotate() async => play('assets/sounds/rotate.wav');
  Future<void> playError() async => play('assets/sounds/error.wav');
  Future<void> playVictory() async => play('assets/sounds/victory.wav');
  Future<void> playGameStart() async => play('assets/sounds/game_start.mp3');
  Future<void> playGameEnd() async => play('assets/sounds/game_end.mp3');
  Future<void> playNicheClose() async => play('assets/sounds/niche_close.mp3');
  Future<void> playButtonClick() async =>
      play('assets/sounds/button_click.mp3');

  void dispose() {
    _player.dispose();
  }
}

import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

class AudioService {
  late final AudioPlayer _startPlayer;
  late final AudioPlayer _endPlayer;

  Future<void> init() async {
    // Configure AVAudioSession for playback — bypasses iOS silent switch.
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration(
      avAudioSessionCategory: AVAudioSessionCategory.playback,
      avAudioSessionCategoryOptions:
          AVAudioSessionCategoryOptions.mixWithOthers,
      avAudioSessionMode: AVAudioSessionMode.defaultMode,
      androidAudioAttributes: AndroidAudioAttributes(
        contentType: AndroidAudioContentType.music,
        usage: AndroidAudioUsage.media,
      ),
      androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransientMayDuck,
    ));

    _startPlayer = AudioPlayer();
    _endPlayer = AudioPlayer();
    await _startPlayer.setAsset('assets/audio/start_cue.mp3');
    await _endPlayer.setAsset('assets/audio/end_cue.mp3');
  }

  Future<void> playStartCue() async {
    await _startPlayer.seek(Duration.zero);
    await _startPlayer.play();
  }

  Future<void> playEndCue() async {
    await _endPlayer.seek(Duration.zero);
    await _endPlayer.play();
  }

  Future<void> dispose() async {
    await _startPlayer.dispose();
    await _endPlayer.dispose();
  }
}

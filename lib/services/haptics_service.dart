import 'package:vibration/vibration.dart';

class HapticsService {
  Future<void> vibrate() async {
    final hasVibrator = await Vibration.hasVibrator() ?? false;
    if (!hasVibrator) return;
    Vibration.vibrate(duration: 100);
  }
}

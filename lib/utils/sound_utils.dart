import 'package:flutter/services.dart';

class SoundUtils {
  static const platform = MethodChannel('app.channel.sound');

  /// Play the system's default UI sound
  /// Silently fails if the sound cannot be played
  static Future<void> playTapSound() async {
    try {
      await platform.invokeMethod('playTapSound');
    } catch (_) {
      // Silently handle any errors to prevent crashes
      // No debug prints in production code
    }
  }
}

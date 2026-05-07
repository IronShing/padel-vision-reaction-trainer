import 'package:flutter_tts/flutter_tts.dart';

class VoiceCoach {
  final FlutterTts _tts = FlutterTts();
  bool _enabled = false;
  bool _initialized = false;

  bool get enabled => _enabled;

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    if (value && !_initialized) {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      _initialized = true;
    }
    if (!value) {
      await _tts.stop();
    }
  }

  Future<void> say(String text) async {
    if (!_enabled) return;
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    await _tts.stop();
  }
}

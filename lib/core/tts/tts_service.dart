import 'package:familyshield/core/result/result.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Supported UI & TTS language codes.
enum AppLanguage {
  en('en', 'en-IN', 'English', 'English (India)'),
  hi('hi', 'hi-IN', 'हिन्दी', 'Hindi'),
  mr('mr', 'mr-IN', 'मराठी', 'Marathi');

  new(this.code, this.ttsLocale, this.nativeName, this.englishName);
  final String code;
  final String ttsLocale;
  final String nativeName;
  final String englishName;

  /// Cycles through English -> Hindi -> Marathi -> English.
  AppLanguage get next {
    const values = AppLanguage.values;
    return values[(index + 1) % values.length];
  }
}

/// Thin wrapper around [FlutterTts] for reading scan results aloud.
class TtsService {
  new() : _tts = FlutterTts();

  final FlutterTts _tts;

  Future<Result<void>> speak({
    required String text,
    required AppLanguage language,
    void Function()? onComplete,
  }) async {
    try {
      await _tts.stop();
      await _tts.setLanguage(language.ttsLocale);
      await _tts.setSpeechRate(0.45); // Slightly slower pace for clarity.
      await _tts.setPitch(1);
      if (onComplete != null) {
        _tts
          ..setCompletionHandler(onComplete)
          ..setCancelHandler(onComplete)
          ..setErrorHandler((_) => onComplete());
      }
      await _tts.speak(text);
      return const Ok<void>(null);
    } on Object {
      return const Err<void>(UnknownFailure());
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Object {
      // Ignore stop failures during teardown.
    }
  }
}

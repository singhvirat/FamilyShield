import 'package:familyshield/core/result/result.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Output of on-device OCR extraction before mandatory user review.
final class OcrExtractionResult {
  const new({required this.text, required this.looksLowQuality});

  final String text;
  final bool looksLowQuality;
}

/// Runs Google ML Kit text recognition strictly on-device (Latin + Devanagari).
/// Images never leave the phone.
class OnDeviceOcrService {
  Future<Result<OcrExtractionResult>> extractFromPath(String imagePath) async {
    final latin = TextRecognizer();
    final devanagari = TextRecognizer(script: TextRecognitionScript.devanagiri);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final latinOut = await latin.processImage(inputImage);
      final devOut = await devanagari.processImage(inputImage);

      final devText = devOut.text.trim();
      final latinText = latinOut.text.trim();

      // Prefer Devanagari output when Devanagari characters are detected;
      // otherwise use Latin output (which handles English URLs accurately).
      final hasDevanagari = RegExp(r'[\u0900-\u097F]').hasMatch(devText);
      final chosen = hasDevanagari ? devText : latinText;

      final looksLowQuality =
          chosen.length < 15 ||
          chosen.contains('') ||
          chosen.split(RegExp(r'\s+')).length < 3;

      return Ok<OcrExtractionResult>(
        OcrExtractionResult(text: chosen, looksLowQuality: looksLowQuality),
      );
    } on Object {
      return const Err<OcrExtractionResult>(UnknownFailure());
    } finally {
      await latin.close();
      await devanagari.close();
    }
  }
}

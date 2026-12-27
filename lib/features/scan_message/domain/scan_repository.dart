import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';

/// Pure Dart contract for scanning messages, OCR text, URLs, and feedback.
abstract interface class ScanRepository {
  Future<Result<ScanResult>> scanMessage({
    required String text,
    required AppLanguage language,
    required String source,
  });

  Future<Result<ScanResult>> scanImageOcrText({
    required String extractedText,
    required AppLanguage language,
    double? ocrConfidence,
  });

  Future<Result<ScanResult>> scanUrl({
    required String url,
    required AppLanguage language,
  });

  Future<Result<void>> submitFeedback({
    required String feedbackType,
    String? scanId,
    String? comments,
  });
}

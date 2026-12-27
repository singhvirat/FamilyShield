import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';

/// Pure Dart contract for scanning messages and reporting wrong/harmful results.
abstract interface class ScanRepository {
  Future<Result<ScanResult>> scanMessage({
    required String text,
    required AppLanguage language,
    required String source,
  });

  Future<Result<void>> submitFeedback({
    required String feedbackType,
    String? scanId,
    String? comments,
  });
}

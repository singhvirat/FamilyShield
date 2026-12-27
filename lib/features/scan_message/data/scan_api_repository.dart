import 'package:dio/dio.dart';
import 'package:familyshield/core/network/api_client.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:familyshield/features/scan_message/domain/scan_repository.dart';
import 'package:uuid/uuid.dart';

/// Calls `/api/v1/scans/*` and `/api/v1/feedback` with `Idempotency-Key`,
/// strict JSON-to-domain mapping, and fail-safe typed error handling.
final class ScanApiRepository implements ScanRepository {
  new({required this._dio, Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Dio _dio;
  final Uuid _uuid;

  @override
  Future<Result<ScanResult>> scanMessage({
    required String text,
    required AppLanguage language,
    required String source,
  }) {
    return _postScan(
      path: '/api/v1/scans/message',
      payload: <String, Object>{
        'text': text,
        'language': language.code,
        'source': source,
      },
      inMemoryText: text,
    );
  }

  @override
  Future<Result<ScanResult>> scanImageOcrText({
    required String extractedText,
    required AppLanguage language,
    double? ocrConfidence,
  }) {
    return _postScan(
      path: '/api/v1/scans/image',
      payload: <String, Object>{
        'extractedText': extractedText,
        'language': language.code,
        'ocrConfidence': ?ocrConfidence,
      },
      inMemoryText: extractedText,
    );
  }

  @override
  Future<Result<ScanResult>> scanUrl({
    required String url,
    required AppLanguage language,
  }) {
    return _postScan(
      path: '/api/v1/scans/url',
      payload: <String, Object>{'url': url, 'language': language.code},
      inMemoryText: url,
    );
  }

  Future<Result<ScanResult>> _postScan({
    required String path,
    required Map<String, Object> payload,
    required String inMemoryText,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: payload,
        options: Options(
          headers: <String, Object>{'Idempotency-Key': _uuid.v4()},
        ),
      );
      final body = response.data;
      if (body == null) return const Err<ScanResult>(ServerFailure());
      return Ok<ScanResult>(_mapScanResult(body, inMemoryText));
    } on DioException catch (e) {
      return Err<ScanResult>(ApiClient.mapDioError(e));
    } on FormatException {
      return const Err<ScanResult>(ServerFailure());
    } on Object {
      return const Err<ScanResult>(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> submitFeedback({
    required String feedbackType,
    String? scanId,
    String? comments,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/v1/feedback',
        data: <String, Object?>{
          if (scanId != null && scanId.isNotEmpty) 'scanId': scanId,
          'feedbackType': feedbackType,
          if (comments != null && comments.isNotEmpty) 'comments': comments,
        },
      );
      return const Ok<void>(null);
    } on DioException catch (e) {
      return Err<void>(ApiClient.mapDioError(e));
    } on Object {
      return const Err<void>(UnknownFailure());
    }
  }

  ScanResult _mapScanResult(Map<String, dynamic> json, String inMemoryText) {
    final riskRaw = json['riskLevel'];
    final idRaw = json['id'];
    final categoryRaw = json['scamCategory'];
    final headlineRaw = json['headline'];
    final summaryRaw = json['summary'];
    final spokenRaw = json['spokenSummary'];
    final createdAtRaw = json['createdAt'];

    if (riskRaw is! String ||
        idRaw is! String ||
        headlineRaw is! String ||
        summaryRaw is! String) {
      throw const FormatException('Missing required scan result fields');
    }

    final actionsRaw = json['recommendedActions'];
    final actions = actionsRaw is List
        ? actionsRaw.whereType<String>().take(3).toList()
        : const <String>[];

    final reasonsRaw = json['reasons'];
    final reasons = <ScanReason>[];
    if (reasonsRaw is List) {
      for (final item in reasonsRaw) {
        if (item is Map<String, dynamic>) {
          final rid = item['id'];
          final label = item['label'];
          final sev = item['severity'];
          final badge = item['badgeNumber'];
          if (rid is String && label is String && sev is String) {
            reasons.add(
              ScanReason(
                id: rid,
                label: label,
                severity: _parseSeverity(sev),
                badgeNumber: badge is int ? badge : null,
              ),
            );
          }
        }
      }
    }

    final spansRaw = json['highlightSpans'];
    final spans = <HighlightSpan>[];
    if (spansRaw is List) {
      for (final item in spansRaw) {
        if (item is Map<String, dynamic>) {
          final start = item['start'];
          final end = item['end'];
          final rid = item['reasonId'];
          final sev = item['severity'];
          final badge = item['badgeNumber'];
          if (start is int &&
              end is int &&
              rid is String &&
              sev is String &&
              start >= 0 &&
              end > start &&
              end <= inMemoryText.length) {
            spans.add(
              HighlightSpan(
                start: start,
                end: end,
                reasonId: rid,
                severity: _parseSeverity(sev),
                badgeNumber: badge is int ? badge : null,
              ),
            );
          }
        }
      }
    }

    return ScanResult(
      id: idRaw,
      riskLevel: _parseRisk(riskRaw),
      scamCategory: categoryRaw is String ? categoryRaw : 'NONE',
      headline: headlineRaw,
      summary: summaryRaw,
      recommendedActions: actions,
      reasons: reasons,
      highlightSpans: spans,
      originalMessageInMemory: inMemoryText,
      spokenSummary: spokenRaw is String
          ? spokenRaw
          : '$headlineRaw. $summaryRaw',
      createdAtLabel: createdAtRaw is String ? createdAtRaw : '',
    );
  }

  RiskLevel _parseRisk(String value) => switch (value) {
    'HIGH' => RiskLevel.high,
    'SUSPICIOUS' => RiskLevel.suspicious,
    'UNCERTAIN' => RiskLevel.uncertain,
    'NO_KNOWN_THREAT_DETECTED' => RiskLevel.noKnownThreatDetected,
    _ => RiskLevel.uncertain,
  };

  ReasonSeverity _parseSeverity(String value) => switch (value) {
    'high' => ReasonSeverity.high,
    'medium' => ReasonSeverity.medium,
    _ => ReasonSeverity.info,
  };
}

/// Local fallback repository used ONLY when `API_BASE_URL` is not configured.
final class LocalFallbackScanRepository implements ScanRepository {
  const new(this._fixtures);

  final LocalPrototypeFixtures _fixtures;

  @override
  Future<Result<ScanResult>> scanMessage({
    required String text,
    required AppLanguage language,
    required String source,
  }) async {
    return Ok<ScanResult>(
      _fixtures.evaluateLocal(text: text, language: language),
    );
  }

  @override
  Future<Result<ScanResult>> scanImageOcrText({
    required String extractedText,
    required AppLanguage language,
    double? ocrConfidence,
  }) async {
    return Ok<ScanResult>(
      _fixtures.evaluateLocal(text: extractedText, language: language),
    );
  }

  @override
  Future<Result<ScanResult>> scanUrl({
    required String url,
    required AppLanguage language,
  }) async {
    return Ok<ScanResult>(
      _fixtures.evaluateLocal(text: url, language: language),
    );
  }

  @override
  Future<Result<void>> submitFeedback({
    required String feedbackType,
    String? scanId,
    String? comments,
  }) async {
    return const Ok<void>(null);
  }
}

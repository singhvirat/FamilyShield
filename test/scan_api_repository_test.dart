import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:familyshield/core/network/api_client.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/data/scan_api_repository.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockAdapter implements HttpClientAdapter {
  new(this._handler);

  final Future<ResponseBody> Function(RequestOptions options) _handler;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastOptions = options;
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ScanApiRepository', () {
    test('sends Idempotency-Key and maps highlight spans cleanly', () async {
      const msg = 'Account blocked today at sbi-kyc-update.xyz';
      final adapter = _MockAdapter((_) async {
        final payload = jsonEncode(<String, Object>{
          'id': '550e8400-e29b-41d4-a716-446655440000',
          'riskLevel': 'HIGH',
          'scamCategory': 'KYC_PHISHING',
          'headline': 'High risk: do not pay or click',
          'summary': 'Fake bank KYC warning.',
          'recommendedActions': <String>['Do not click', 'Call your bank'],
          'reasons': <Map<String, Object>>[
            <String, Object>{
              'id': 'r1',
              'label': 'Suspicious link',
              'severity': 'high',
              'badgeNumber': 1,
            },
          ],
          'highlightSpans': <Map<String, Object>>[
            <String, Object>{
              'start': 25,
              'end': 43,
              'reasonId': 'r1',
              'severity': 'high',
              'badgeNumber': 1,
            },
          ],
          'spokenSummary': 'High risk.',
          'createdAt': '2026-12-27T05:00:00Z',
        });
        return ResponseBody.fromString(
          payload,
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>['application/json'],
          },
        );
      });

      final dio = ApiClient.create(
        baseUrl: 'https://api.example.com',
        adapter: adapter,
      );
      final repo = ScanApiRepository(dio: dio);
      final result = await repo.scanMessage(
        text: msg,
        language: AppLanguage.en,
        source: 'share',
      );

      expect(adapter.lastOptions?.headers['Idempotency-Key'], isA<String>());
      expect(result, isA<Ok<ScanResult>>());
      final ok = result as Ok<ScanResult>;
      expect(ok.value.riskLevel, RiskLevel.high);
      expect(ok.value.highlightSpans.length, 1);
      final span = ok.value.highlightSpans.first;
      expect(msg.substring(span.start, span.end), 'sbi-kyc-update.xyz');
    });

    test('fails safe on unknown riskLevel string -> uncertain', () async {
      final adapter = _MockAdapter((_) async {
        final payload = jsonEncode(<String, Object>{
          'id': 'id-1',
          'riskLevel': 'TOTALLY_SAFE_UNKNOWN',
          'headline': 'Check',
          'summary': 'Summary',
          'recommendedActions': <String>[],
          'reasons': <Object>[],
          'highlightSpans': <Object>[],
        });
        return ResponseBody.fromString(
          payload,
          200,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>['application/json'],
          },
        );
      });

      final dio = ApiClient.create(
        baseUrl: 'https://api.example.com',
        adapter: adapter,
      );
      final repo = ScanApiRepository(dio: dio);
      final result = await repo.scanMessage(
        text: 'hello',
        language: AppLanguage.en,
        source: 'paste',
      );
      expect((result as Ok<ScanResult>).value.riskLevel, RiskLevel.uncertain);
    });

    test('maps connection error to NetworkFailure (never fake safe)', () async {
      final adapter = _MockAdapter((options) async {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });

      final dio = ApiClient.create(
        baseUrl: 'https://api.example.com',
        adapter: adapter,
      );
      final repo = ScanApiRepository(dio: dio);
      final result = await repo.scanMessage(
        text: 'suspicious',
        language: AppLanguage.en,
        source: 'paste',
      );
      expect(result, isA<Err<ScanResult>>());
      expect((result as Err<ScanResult>).failure, isA<NetworkFailure>());
    });
  });
}

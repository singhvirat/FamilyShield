import 'package:familyshield/core/config/app_config.dart';
import 'package:familyshield/core/network/api_client.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/features/scan_message/data/scan_api_repository.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:familyshield/features/scan_message/domain/scan_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Manages the active app language (English / Hindi / Marathi).
class LocaleNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => AppLanguage.en;

  AppLanguage get language => state;
  set language(AppLanguage language) => state = language;

  void cycle() => state = state.next;
}

final localeProvider = NotifierProvider<LocaleNotifier, AppLanguage>(
  LocaleNotifier.new,
);

/// Holds the active scan result strictly in memory (never persisted).
class ActiveScanNotifier extends Notifier<ScanResult?> {
  @override
  ScanResult? build() => null;

  ScanResult? get result => state;
  set result(ScanResult? result) => state = result;

  void clear() => state = null;
}

final activeScanProvider = NotifierProvider<ActiveScanNotifier, ScanResult?>(
  ActiveScanNotifier.new,
);

final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.stop);
  return service;
});

final prototypeFixturesProvider = Provider<LocalPrototypeFixtures>(
  (ref) => const LocalPrototypeFixtures(),
);

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  if (AppConfig.hasRemoteApi) {
    final dio = ApiClient.create(baseUrl: AppConfig.apiBaseUrl);
    ref.onDispose(dio.close);
    return ScanApiRepository(dio: dio);
  }
  return LocalFallbackScanRepository(ref.read(prototypeFixturesProvider));
});

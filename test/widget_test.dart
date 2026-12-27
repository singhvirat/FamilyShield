import 'package:familyshield/app/app.dart';
import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_theme.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/share/share_intent_service.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/emergency/presentation/emergency_screen.dart';
import 'package:familyshield/features/home/presentation/home_screen.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:familyshield/features/scan_message/presentation/check_message_screen.dart';
import 'package:familyshield/features/scan_message/presentation/scan_result_screen.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrapScreen(Widget child, {double textScale = 1.0}) {
  return ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light(),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: child,
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Result sealed class', () {
    test('returns Ok and Err values cleanly', () {
      const ok = Ok<int>(42);
      const err = Err<int>(NetworkFailure());
      expect(ok.value, 42);
      expect(err.failure, isA<NetworkFailure>());
    });
  });

  group('LocalPrototypeFixtures', () {
    const fixtures = LocalPrototypeFixtures();

    test('flags KYC scam as high with highlight spans', () {
      final res = fixtures.evaluateLocal(
        text: LocalPrototypeFixtures.sampleKycText,
        language: AppLanguage.en,
      );
      expect(res.riskLevel, RiskLevel.high);
      expect(res.highlightSpans.length, 2);
      expect(res.recommendedActions.length, lessThanOrEqualTo(3));
    });

    test('returns neutral noKnownThreatDetected for family message', () {
      final res = fixtures.evaluateLocal(
        text: LocalPrototypeFixtures.sampleFamilyText,
        language: AppLanguage.hi,
      );
      expect(res.riskLevel, RiskLevel.noKnownThreatDetected);
      expect(res.highlightSpans, isEmpty);
    });
  });

  group('ShareIntentService', () {
    test('handles missing plugin safely without throwing', () async {
      final service = ShareIntentService(
        channel: const MethodChannel('com.familyshield.app/share_missing_test'),
      );
      final value = await service.consumeInitialSharedText();
      expect(value, isNull);
      await service.dispose();
    });
  });

  group('FamilyShield UI & accessibility tests', () {
    testWidgets('Welcome screen switches to Hindi and navigates to Home', (
      tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: FamilyShieldApp()));
      await tester.pumpAndSettle();

      expect(find.text('Choose your language'), findsOneWidget);
      await tester.tap(find.text('हिन्दी'));
      await tester.pumpAndSettle();
      expect(find.text('अपनी भाषा चुनें'), findsOneWidget);

      await tester.tap(find.text('आगे बढ़ें'));
      await tester.pumpAndSettle();
      expect(find.text('स्कैम की जाँच करें'), findsOneWidget);
    });

    testWidgets('Home screen renders cleanly at 200% text scaling', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapScreen(const HomeScreen(), textScale: 2));
      await tester.pumpAndSettle();
      expect(find.text('Check for Scam'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lost money? Call 1930'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lost money? Call 1930'), findsOneWidget);
    });

    testWidgets('CheckMessageScreen pre-fills shared WhatsApp text', (
      tester,
    ) async {
      const shared = 'Urgent KYC update via suspicious-bank.xyz';
      await tester.pumpWidget(
        _wrapScreen(const CheckMessageScreen(initialText: shared)),
      );
      await tester.pumpAndSettle();
      expect(find.text(shared), findsOneWidget);
    });

    testWidgets('Result screen displays neutral slate verdict and 1930 CTA', (
      tester,
    ) async {
      const fixtures = LocalPrototypeFixtures();
      final neutral = fixtures.byKey('family', AppLanguage.en);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            activeScanProvider.overrideWith(() => _SeededScanNotifier(neutral)),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const ScanResultScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No known threat found'), findsOneWidget);
      expect(find.text('Call 1930'), findsOneWidget);
      expect(find.text('Alert family'), findsOneWidget);
    });

    testWidgets('Emergency screen renders 1930 offline without login', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapScreen(const EmergencyScreen()));
      await tester.pumpAndSettle();
      expect(find.text('1930'), findsOneWidget);
      expect(find.text('Open cybercrime.gov.in'), findsOneWidget);
    });
  });
}

class _SeededScanNotifier extends ActiveScanNotifier {
  new(this._seed);
  final ScanResult _seed;

  @override
  ScanResult? build() => _seed;
}

import 'package:familyshield/app/app.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  group('FamilyShield UI smoke tests', () {
    testWidgets('Welcome screen allows switching language and opening Home', (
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
  });
}

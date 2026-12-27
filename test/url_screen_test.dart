import 'package:familyshield/app/theme/app_theme.dart';
import 'package:familyshield/features/scan_url/presentation/check_url_screen.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('CheckUrlScreen blocks non-http schemes like javascript:', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: const CheckUrlScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'javascript:alert(1)');
    await tester.tap(find.text('Check This Link'));
    await tester.pumpAndSettle();

    expect(
      find.text('Only full http:// or https:// website links can be checked.'),
      findsOneWidget,
    );
  });
}

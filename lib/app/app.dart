import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/router/app_router.dart';
import 'package:familyshield/app/theme/app_theme.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root Material 3 application configured with EN/HI/MR localization.
class FamilyShieldApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeLang = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'FamilyShield',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: Locale(activeLang.code),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: appRouter,
    );
  }
}

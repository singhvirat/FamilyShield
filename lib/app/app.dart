import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/router/app_router.dart';
import 'package:familyshield/app/theme/app_theme.dart';
import 'package:familyshield/core/share/share_intent_service.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Root Material 3 application configured with EN/HI/MR localization and
/// explicit OS share-intent routing into the message scanner.
class FamilyShieldApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FamilyShieldApp> createState() => _FamilyShieldAppState();
}

class _FamilyShieldAppState extends ConsumerState<FamilyShieldApp> {
  final ShareIntentService _shareService = ShareIntentService();

  @override
  void initState() {
    super.initState();
    _shareService
      ..startListening()
      ..sharedTextStream.listen(_openSharedMessage);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final initial = await _shareService.consumeInitialSharedText();
      if (initial != null && mounted) {
        _openSharedMessage(initial);
      }
    });
  }

  void _openSharedMessage(String text) {
    appRouter.go('/home');
    // Push scanner pre-filled strictly in memory; never auto-scans or saves.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(appRouter.push('/scan/message', extra: text));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_shareService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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

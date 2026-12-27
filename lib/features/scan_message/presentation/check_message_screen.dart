import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S05 — Check Message screen (paste text or explicit WhatsApp share).
class CheckMessageScreen extends ConsumerStatefulWidget {
  const new({super.key, this.initialText});

  final String? initialText;

  @override
  ConsumerState<CheckMessageScreen> createState() => _CheckMessageScreenState();
}

class _CheckMessageScreenState extends ConsumerState<CheckMessageScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialText ?? LocalPrototypeFixtures.sampleKycText,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _runCheck() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final lang = ref.read(localeProvider);
    final result = ref
        .read(prototypeFixturesProvider)
        .evaluateLocal(text: text, language: lang);
    ref.read(activeScanProvider.notifier).result = result;
    unawaited(context.push('/result'));
  }

  void _openFixture(String key) {
    final lang = ref.read(localeProvider);
    final result = ref.read(prototypeFixturesProvider).byKey(key, lang);
    ref.read(activeScanProvider.notifier).result = result;
    unawaited(context.push('/result'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.checkMessageTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchPill(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, color: AppColors.primaryNavy),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.pastePrivacyNote,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.messageTextLabel,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _controller,
                    maxLines: 6,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(hintText: l10n.pasteHint),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _runCheck,
              icon: const Icon(Icons.verified_user_outlined),
              label: Text(l10n.analyzeMessageBtn),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.tryExampleLabel,
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: Text(l10n.sampleKyc),
                  labelStyle: const TextStyle(
                    color: AppColors.riskHigh,
                    fontWeight: FontWeight.w700,
                  ),
                  onPressed: () => _openFixture('kyc'),
                ),
                ActionChip(
                  label: Text(l10n.sampleJob),
                  labelStyle: const TextStyle(
                    color: AppColors.riskSuspicious,
                    fontWeight: FontWeight.w700,
                  ),
                  onPressed: () => _openFixture('job'),
                ),
                ActionChip(
                  label: Text(l10n.sampleFamily),
                  labelStyle: const TextStyle(
                    color: AppColors.riskNeutral,
                    fontWeight: FontWeight.w700,
                  ),
                  onPressed: () => _openFixture('family'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.demoModeNotice,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

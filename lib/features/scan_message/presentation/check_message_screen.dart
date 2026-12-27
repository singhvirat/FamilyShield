import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/config/app_config.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/features/scan_message/data/local_prototype_fixtures.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S05 — Check Message screen (paste text or explicit WhatsApp share).
/// Handles loading, inline error/offline (fail-safe — never claims safe),
/// and success states cleanly.
class CheckMessageScreen extends ConsumerStatefulWidget {
  const new({super.key, this.initialText});

  final String? initialText;

  @override
  ConsumerState<CheckMessageScreen> createState() => _CheckMessageScreenState();
}

class _CheckMessageScreenState extends ConsumerState<CheckMessageScreen> {
  late final TextEditingController _controller;
  bool _isLoading = false;
  Failure? _failure;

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

  Future<void> _runCheck() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;
    setState(() {
      _isLoading = true;
      _failure = null;
    });

    final lang = ref.read(localeProvider);
    final source = widget.initialText != null ? 'share' : 'paste';
    final outcome = await ref
        .read(scanRepositoryProvider)
        .scanMessage(text: text, language: lang, source: source);
    if (!mounted) return;

    switch (outcome) {
      case Ok(value: final scanResult):
        setState(() => _isLoading = false);
        ref.read(activeScanProvider.notifier).result = scanResult;
        unawaited(context.push('/result'));
      case Err(:final failure):
        setState(() {
          _isLoading = false;
          _failure = failure;
        });
    }
  }

  void _openFixture(String key) {
    if (_isLoading) return;
    final lang = ref.read(localeProvider);
    final result = ref.read(prototypeFixturesProvider).byKey(key, lang);
    ref.read(activeScanProvider.notifier).result = result;
    unawaited(context.push('/result'));
  }

  String _errorMessage(Failure failure) => switch (failure) {
    NetworkFailure() => 'No internet connection right now. Please treat unknown messages carefully or call 1930 if you lost money.',
    TimeoutFailure() => 'The check took too long. Please try again — do not pay or click suspicious links.',
    RateLimitedFailure() =>
      'Too many checks right now. Please wait a minute and try again.',
    UnauthorizedFailure() => 'Please sign in again to check this message.',
    _ => 'Could not complete the check right now. Treat unknown messages carefully.',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final failure = _failure;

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
            if (failure != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.riskSuspiciousContainer,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.riskSuspicious.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.riskSuspicious,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage(failure),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.riskSuspiciousDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: _runCheck,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              unawaited(context.push('/emergency')),
                          icon: const Icon(
                            Icons.call,
                            color: AppColors.riskHigh,
                          ),
                          label: Text(
                            l10n.call1930,
                            style: const TextStyle(color: AppColors.riskHigh),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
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
                    enabled: !_isLoading,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(hintText: l10n.pasteHint),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isLoading ? null : _runCheck,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.verified_user_outlined),
              label: Text(
                _isLoading ? 'Checking carefully...' : l10n.analyzeMessageBtn,
              ),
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
            if (!AppConfig.hasRemoteApi) ...[
              const SizedBox(height: 14),
              Text(
                l10n.demoModeNotice,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

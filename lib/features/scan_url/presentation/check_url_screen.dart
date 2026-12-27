import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S07 — Safe URL Scanner screen.
/// NEVER opens links on the device; validates http/https scheme strictly.
class CheckUrlScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CheckUrlScreen> createState() => _CheckUrlScreenState();
}

class _CheckUrlScreenState extends ConsumerState<CheckUrlScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validateUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return 'Please paste a website link to check.';
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      return 'Only full http:// or https:// website links can be checked.';
    }
    return null;
  }

  Future<void> _checkUrl() async {
    final validationError = _validateUrl(_controller.text);
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    final lang = ref.read(localeProvider);
    final outcome = await ref
        .read(scanRepositoryProvider)
        .scanUrl(url: _controller.text.trim(), language: lang);
    if (!mounted) return;

    switch (outcome) {
      case Ok(value: final scanResult):
        setState(() => _isLoading = false);
        ref.read(activeScanProvider.notifier).result = scanResult;
        unawaited(context.push('/result'));
      case Err():
        setState(() {
          _isLoading = false;
          _error = 'Could not verify this link right now. Do NOT open unknown links.';
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.checkLink),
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
                  const Icon(
                    Icons.shield_outlined,
                    color: AppColors.primaryNavy,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'We never open the link on your phone. Shortened links are treated with extra caution.',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (error != null) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.riskSuspiciousContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  error,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.riskSuspiciousDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Website link',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.url,
                    enabled: !_isLoading,
                    style: theme.textTheme.bodyLarge,
                    decoration: const InputDecoration(
                      hintText: 'https://example.com/kyc',
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text('No auto-open')),
                      Chip(label: Text('Lookalike check')),
                      Chip(label: Text('SSRF-safe')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _isLoading ? null : _checkUrl,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.link),
              label: Text(_isLoading ? 'Checking link...' : 'Check This Link'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/result/result.dart';
import 'package:familyshield/core/tts/tts_service.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S08 — Flagship Result Screen.
/// Verdict + Read Aloud + <=3 steps + inline highlighted words + Report +
/// sticky Alert Family & Call 1930 buttons. Never uses green "safe".
class ScanResultScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  late final TtsService _tts;
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(ttsServiceProvider);
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

  Future<void> _toggleSpeak(ScanResult result) async {
    final tts = _tts;
    if (_speaking) {
      await tts.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    final lang = ref.read(localeProvider);
    setState(() => _speaking = true);
    final outcome = await tts.speak(
      text: result.spokenSummary,
      language: lang,
      onComplete: () {
        if (mounted) setState(() => _speaking = false);
      },
    );
    if (outcome is Err<void> && mounted) {
      setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = ref.watch(localeProvider);
    final active =
        ref.watch(activeScanProvider) ??
        ref.read(prototypeFixturesProvider).byKey('kyc', lang);
    final style = _RiskVisualStyle.from(active.riskLevel, l10n);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.resultTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSwitchPill(),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.hero),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [style.bgLight, style.bg],
                ),
                border: Border.all(
                  color: style.accent.withValues(alpha: 0.28),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(style.icon, color: style.accent, size: 32),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                style.eyebrow,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  color: style.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              active.headline,
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: style.textDark,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    active.summary,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: style.textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: () => _toggleSpeak(active),
                    icon: Icon(
                      _speaking
                          ? Icons.stop_circle_outlined
                          : Icons.volume_up_outlined,
                    ),
                    label: Text(
                      _speaking ? l10n.stopListening : l10n.listenToResult,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            StepTimelineCard(
              title: l10n.whatToDoNext,
              steps: active.recommendedActions.take(3).toList(),
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.whyWeFlagged,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.primaryNavy,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.riskNeutralContainerLight,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l10n.notSavedChip,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.messageCheckedLabel.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _HighlightedMessageText(
                          text: active.originalMessageInMemory,
                          spans: active.highlightSpans,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final reason in active.reasons) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (reason.badgeNumber != null)
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: style.accent,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${reason.badgeNumber}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            )
                          else
                            Container(
                              width: 8,
                              height: 8,
                              margin: const EdgeInsets.only(
                                top: 8,
                                left: 4,
                                right: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.riskNeutral,
                                shape: BoxShape.circle,
                              ),
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              reason.label,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 20),
                  Text(
                    l10n.ephemeralPrivacyNote,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyTint,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.aiDisclaimer,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.riskNeutralDark,
                      fontSize: 14,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _showReportSheet(context, l10n, active.id),
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(l10n.reportWrongResult),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _showAlertSheet(context, l10n),
                  icon: const Icon(Icons.notifications_outlined, size: 20),
                  label: Text(l10n.alertFamily),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.riskHigh,
                  ),
                  onPressed: () => context.push('/emergency'),
                  icon: const Icon(Icons.call, size: 20),
                  label: Text(l10n.call1930),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAlertSheet(BuildContext context, AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.alertModalTitle,
              style: Theme.of(ctx).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(l10n.alertModalSub, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.cancelBtn),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.alertSentSnack)),
                      );
                    },
                    child: Text(l10n.sendAlertBtn),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showReportSheet(
    BuildContext context,
    AppLocalizations l10n,
    String scanId,
  ) {
    final options = <(String, String)>[
      ('false_negative', l10n.reportMissedScam),
      ('false_positive', l10n.reportFalsePositive),
      ('harmful_output', l10n.reportConfusing),
    ];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportModalTitle,
              style: Theme.of(ctx).textTheme.headlineMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.reportModalSub,
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            for (final option in options)
              ListTile(
                leading: const Icon(
                  Icons.flag_outlined,
                  color: AppColors.primaryNavy,
                ),
                title: Text(option.$2),
                onTap: () async {
                  Navigator.pop(ctx);
                  final outcome = await ref
                      .read(scanRepositoryProvider)
                      .submitFeedback(
                        feedbackType: option.$1,
                        scanId: scanId.startsWith('demo-') ? null : scanId,
                      );
                  if (!context.mounted) return;
                  final msg = outcome is Ok<void>
                      ? l10n.reportSentSnack
                      : 'Could not send report right now. Please try again later.';
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(msg)));
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedMessageText extends StatelessWidget {
  const new({required this.text, required this.spans});

  final String text;
  final List<HighlightSpan> spans;

  @override
  Widget build(BuildContext context) {
    if (spans.isEmpty) {
      return Text(text, style: Theme.of(context).textTheme.bodyLarge);
    }
    final sorted = [...spans]..sort((a, b) => a.start.compareTo(b.start));
    final children = <InlineSpan>[];
    var cursor = 0;

    for (final span in sorted) {
      if (span.start < cursor ||
          span.end > text.length ||
          span.start >= span.end) {
        continue;
      }
      if (span.start > cursor) {
        children.add(TextSpan(text: text.substring(cursor, span.start)));
      }
      final isHigh = span.severity == ReasonSeverity.high;
      final bg = isHigh
          ? AppColors.riskHighContainer
          : AppColors.riskSuspiciousContainer;
      final fg = isHigh ? AppColors.riskHighDark : AppColors.riskSuspiciousDark;
      final accent = isHigh ? AppColors.riskHigh : AppColors.riskSuspicious;
      children.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(7),
              border: Border(bottom: BorderSide(color: accent, width: 2.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text.substring(span.start, span.end),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
                if (span.badgeNumber != null) ...[
                  const SizedBox(width: 4),
                  Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${span.badgeNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
      cursor = span.end;
    }
    if (cursor < text.length) {
      children.add(TextSpan(text: text.substring(cursor)));
    }
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodyLarge,
        children: children,
      ),
    );
  }
}

final class _RiskVisualStyle {
  const new({
    required this.accent,
    required this.textDark,
    required this.bg,
    required this.bgLight,
    required this.icon,
    required this.eyebrow,
  });

  factory from(RiskLevel level, AppLocalizations l10n) {
    return switch (level) {
      RiskLevel.high => _RiskVisualStyle(
        accent: AppColors.riskHigh,
        textDark: AppColors.riskHighDark,
        bg: AppColors.riskHighContainer,
        bgLight: AppColors.riskHighContainerLight,
        icon: Icons.gpp_maybe_outlined,
        eyebrow: l10n.eyebrowHigh,
      ),
      RiskLevel.suspicious => _RiskVisualStyle(
        accent: AppColors.riskSuspicious,
        textDark: AppColors.riskSuspiciousDark,
        bg: AppColors.riskSuspiciousContainer,
        bgLight: AppColors.riskSuspiciousContainerLight,
        icon: Icons.warning_amber_rounded,
        eyebrow: l10n.eyebrowSuspicious,
      ),
      RiskLevel.uncertain => _RiskVisualStyle(
        accent: AppColors.riskNeutral,
        textDark: AppColors.riskNeutralDark,
        bg: AppColors.riskNeutralContainer,
        bgLight: AppColors.riskNeutralContainerLight,
        icon: Icons.help_outline,
        eyebrow: l10n.eyebrowUncertain,
      ),
      RiskLevel.noKnownThreatDetected => _RiskVisualStyle(
        accent: AppColors.riskNeutral,
        textDark: AppColors.riskNeutralDark,
        bg: AppColors.riskNeutralContainer,
        bgLight: AppColors.riskNeutralContainerLight,
        icon: Icons.shield_outlined,
        eyebrow: l10n.eyebrowNeutral,
      ),
    };
  }

  final Color accent;
  final Color textDark;
  final Color bg;
  final Color bgLight;
  final IconData icon;
  final String eyebrow;
}

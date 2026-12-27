import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/config/app_config.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// S11 — Offline, login-free Emergency Help screen (`ACTION_DIAL` tel:1930).
class EmergencyScreen extends StatelessWidget {
  const new({super.key});

  Future<void> _dial1930(BuildContext context, AppLocalizations l10n) async {
    final uri = Uri(scheme: 'tel', path: AppConfig.emergencyHelpline);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.dialerFallback)));
    }
  }

  Future<void> _openPortal(BuildContext context) async {
    final uri = Uri.parse(AppConfig.cybercrimePortalUrl);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(l10n.emergencyTitle),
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.hero),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.riskHigh, Color(0xFF8C1D18)],
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x33FFFFFF),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.emergencyOfflineBadge,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    AppConfig.emergencyHelpline,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.emergencySub,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.riskHighContainer,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.riskHigh,
              ),
              onPressed: () => _dial1930(context, l10n),
              icon: const Icon(Icons.call),
              label: Text(l10n.call1930),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _openPortal(context),
              icon: const Icon(Icons.open_in_new),
              label: Text(l10n.openPortalBtn),
            ),
            const SizedBox(height: 14),
            StepTimelineCard(
              steps: [
                l10n.emergencyStep1,
                l10n.emergencyStep2,
                l10n.emergencyStep3,
                l10n.emergencyStep4,
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.riskSuspiciousContainer,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.riskSuspicious.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                l10n.recoveryWarning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.riskSuspiciousDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const IndependentNotice(),
          ],
        ),
      ),
    );
  }
}

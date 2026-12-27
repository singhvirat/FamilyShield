import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/features/scan_message/domain/scan_models.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S09 — History screen showing metadata-only summaries (no raw message text).
class HistoryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = ref.watch(localeProvider);
    final items = ref.read(prototypeFixturesProvider).historyItems();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.historyTitle,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
                const LanguageSwitchPill(),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.historySub, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            for (final item in items) ...[
              _HistoryCard(
                item: item,
                onTap: () {
                  final res = ref
                      .read(prototypeFixturesProvider)
                      .byKey(item.fixtureKey, lang);
                  ref.read(activeScanProvider.notifier).result = res;
                  unawaited(context.push('/result'));
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
      bottomNavigationBar: const FamilyBottomNav(selectedIndex: 1),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const new({required this.item, required this.onTap});

  final ScanSummaryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (accent, bg, icon, badge) = switch (item.riskLevel) {
      RiskLevel.high => (
        AppColors.riskHigh,
        AppColors.riskHighContainer,
        Icons.gpp_maybe_outlined,
        'High risk',
      ),
      RiskLevel.suspicious => (
        AppColors.riskSuspicious,
        AppColors.riskSuspiciousContainer,
        Icons.warning_amber_rounded,
        'Suspicious',
      ),
      _ => (
        AppColors.riskNeutral,
        AppColors.riskNeutralContainer,
        Icons.shield_outlined,
        'No known sign',
      ),
    };
    return SurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadii.iconWell),
            ),
            child: Icon(icon, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                      ),
                    ),
                    Text(
                      '${item.inputTypeLabel} · ${item.dateLabel}',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

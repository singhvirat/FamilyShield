import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:material_ui/material_ui.dart';

/// S10 — Family protection screen (consent-first; admins cannot view private scans).
class FamilyScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const members = [
      ('Asha Kulkarni', 'You', 'Member', 'A', AppColors.primaryNavy),
      ('Rohan Kulkarni', 'Son', 'Admin', 'R', Color(0xFF334155)),
      ('Meera Deshmukh', 'Daughter', 'Member', 'M', AppColors.textMuted),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.familyTitle,
                    style: theme.textTheme.displaySmall,
                  ),
                ),
                const LanguageSwitchPill(),
              ],
            ),
            const SizedBox(height: 12),
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, color: AppColors.primaryNavy),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.familyPrivacyNote,
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final m in members) ...[
              SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: m.$5,
                      child: Text(
                        m.$4,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m.$1, style: theme.textTheme.titleMedium),
                          Text(
                            m.$2,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navyTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        m.$3,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Consent-based family invites connect in Phase 4.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.person_add_outlined),
              label: Text(l10n.inviteMember),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const FamilyBottomNav(selectedIndex: 2),
    );
  }
}

import 'dart:async';

import 'package:familyshield/app/di/app_providers.dart';
import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/l10n/generated/app_localizations.dart';
import 'package:familyshield/shared/widgets/common_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S04 — Calm modern Material 3 Home screen designed first for senior citizens.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = ref.watch(localeProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryNavy,
                  child: Text(
                    'A',
                    style: TextStyle(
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
                      Text(
                        l10n.goodMorning,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        l10n.demoUserName,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ],
                  ),
                ),
                const LanguageSwitchPill(),
              ],
            ),
            const SizedBox(height: 16),
            _HeroCheckCard(onTap: () => context.push('/scan/message')),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _BentoTile(
                    icon: Icons.image_outlined,
                    title: l10n.screenshot,
                    subtitle: l10n.screenshotSub,
                    onTap: () => _showPhaseNote(context, l10n.comingInPhase3),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BentoTile(
                    icon: Icons.link,
                    title: l10n.checkLink,
                    subtitle: l10n.checkLinkSub,
                    onTap: () => _showPhaseNote(context, l10n.comingInPhase3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SurfaceCard(
              onTap: () => context.go('/family'),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const _AvatarStack(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.familyCircle,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          l10n.familyCount,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.riskNeutralContainerLight,
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.latestCheck.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppColors.textMuted,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/history'),
                  child: Text(l10n.seeAll),
                ),
              ],
            ),
            SurfaceCard(
              onTap: () {
                final result = ref
                    .read(prototypeFixturesProvider)
                    .byKey('kyc', lang);
                ref.read(activeScanProvider.notifier).result = result;
                unawaited(context.push('/result'));
              },
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppColors.riskHighContainer,
                      borderRadius: BorderRadius.circular(AppRadii.iconWell),
                    ),
                    child: const Icon(
                      Icons.gpp_maybe_outlined,
                      color: AppColors.riskHigh,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'KYC Phishing',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.riskHighContainer,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text(
                                'High risk',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.riskHighDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Today',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: AppColors.riskHighContainer,
              borderRadius: BorderRadius.circular(AppRadii.card),
              child: InkWell(
                onTap: () => context.push('/emergency'),
                borderRadius: BorderRadius.circular(AppRadii.card),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 66),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    border: Border.all(color: const Color(0x38B3261E)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.riskHigh,
                        child: Icon(Icons.call, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.lostMoneyCall1930,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.riskHighDark,
                              ),
                            ),
                            Text(
                              l10n.helpline24x7,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                color: AppColors.riskHigh,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: AppColors.riskHigh,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const IndependentNotice(),
          ],
        ),
      ),
      bottomNavigationBar: const FamilyBottomNav(selectedIndex: 0),
    );
  }

  void _showPhaseNote(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _HeroCheckCard extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.hero),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryNavy,
            AppColors.primaryNavyMid,
            AppColors.primaryNavyLight,
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380B2545),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.hero),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.hero),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x28FFFFFF),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.shield_outlined,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l10n.heroEyebrow,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.checkForScam,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.checkForScamSub,
                            style: const TextStyle(
                              color: Color(0xFFDBE4F0),
                              fontSize: 17,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: const Color(0x28FFFFFF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.startCheck,
                        style: const TextStyle(
                          color: AppColors.primaryNavy,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: AppColors.primaryNavy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BentoTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 112),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.navyTint,
                borderRadius: BorderRadius.circular(AppRadii.iconWell),
              ),
              child: Icon(icon, color: AppColors.primaryNavy, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    const members = [
      ('A', AppColors.primaryNavy),
      ('R', Color(0xFF334155)),
      ('M', AppColors.textMuted),
    ];
    return SizedBox(
      width: 82,
      height: 36,
      child: Stack(
        children: [
          for (var i = 0; i < members.length; i++)
            Positioned(
              left: i * 22.0,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: members[i].$2,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  members[i].$1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

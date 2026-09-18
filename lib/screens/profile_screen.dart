import 'package:flutter/material.dart';

import '../app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AnukulScope.of(context);
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              112,
            ),
            sliver: SliverList.list(
              children: [
                Text('Profile', style: context.text.headlineLarge),
                const SizedBox(height: AppSpace.xl),
                const _ProfileHero(),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Athlete profile'),
                const SizedBox(height: AppSpace.sm),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.xs,
                  ),
                  child: Column(
                    children: [
                      _ProfileRow(
                        icon: Icons.badge_outlined,
                        title: 'Athlete Profile',
                        subtitle: 'Sport, movement and training level',
                        onTap: () => showFeatureSheet(
                          context,
                          title: 'Athlete Profile',
                          description:
                              'Naveen trains in wheelchair racing with a focus on efficient, repeatable propulsion mechanics.',
                          icon: Icons.badge_outlined,
                        ),
                      ),
                      _ProfileRow(
                        icon: Icons.tune_rounded,
                        title: 'Training Preferences',
                        subtitle: 'Goals, prompts and session defaults',
                        onTap: () => showFeatureSheet(
                          context,
                          title: 'Training Preferences',
                          description:
                              'Your default movement is wheelchair propulsion using a side-view camera angle.',
                          icon: Icons.tune_rounded,
                        ),
                      ),
                      _ProfileRow(
                        icon: Icons.accessibility_new_rounded,
                        title: 'Accessibility',
                        subtitle: 'Display, motion and feedback options',
                        onTap: () => showFeatureSheet(
                          context,
                          title: 'Accessibility',
                          description:
                              'Anukul follows your device text-size and reduced-motion preferences. More display controls are planned.',
                          icon: Icons.accessibility_new_rounded,
                          child: const _AccessibilityPreview(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('App settings'),
                const SizedBox(height: AppSpace.sm),
                AppCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.xs,
                  ),
                  child: Column(
                    children: [
                      _ProfileRow(
                        icon: Icons.notifications_none_rounded,
                        title: 'Notifications',
                        subtitle: state.notificationsEnabled
                            ? 'Session reminders are on'
                            : 'Session reminders are off',
                        trailing: Switch(
                          value: state.notificationsEnabled,
                          activeTrackColor: AppColors.forest,
                          onChanged: state.setNotifications,
                        ),
                        onTap: () => state.setNotifications(
                          !state.notificationsEnabled,
                        ),
                      ),
                      _ProfileRow(
                        icon: Icons.shield_outlined,
                        title: 'Privacy',
                        subtitle: 'Video and movement data controls',
                        onTap: () => showFeatureSheet(
                          context,
                          title: 'Privacy',
                          description:
                              'This prototype does not upload or store real video. All session information is local sample data.',
                          icon: Icons.shield_outlined,
                        ),
                      ),
                      _ProfileRow(
                        icon: Icons.info_outline_rounded,
                        title: 'About Anukul',
                        subtitle: 'Product vision and prototype notes',
                        onTap: () => showFeatureSheet(
                          context,
                          title: 'About Anukul',
                          description:
                              'Anukul is building accessible movement analysis for adaptive athletes using an ordinary smartphone camera.',
                          icon: Icons.info_outline_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                Center(
                  child: Text(
                    'Prototype Version 0.1',
                    style: context.text.bodySmall?.copyWith(
                      color: AppColors.inkMuted.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.forestDeep,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.mint,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            alignment: Alignment.center,
            child: Text(
              'N',
              style: context.text.headlineLarge?.copyWith(
                color: AppColors.forestDeep,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Naveen',
                  style: context.text.headlineMedium?.copyWith(
                    color: AppColors.paper,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Wheelchair Racing',
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.sage,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.mint,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '8 sessions completed',
                      style: context.text.bodySmall?.copyWith(
                        color: AppColors.mint,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.sageSoft,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: AppColors.forest, size: 21),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: 3),
                  Text(subtitle, style: context.text.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.xs),
            trailing ??
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.inkMuted,
                ),
          ],
        ),
      ),
    );
  }
}

class _AccessibilityPreview extends StatelessWidget {
  const _AccessibilityPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.sageSoft,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: const Column(
        children: [
          _PreviewRow(label: 'Comfortable touch targets'),
          SizedBox(height: AppSpace.sm),
          _PreviewRow(label: 'System text scaling'),
          SizedBox(height: AppSpace.sm),
          _PreviewRow(label: 'Reduced motion support'),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            color: AppColors.success, size: 20),
        const SizedBox(width: AppSpace.xs),
        Expanded(child: Text(label)),
      ],
    );
  }
}

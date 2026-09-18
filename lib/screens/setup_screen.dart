import 'package:flutter/material.dart';

import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'camera_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  String _angle = 'Side View';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 72,
        leading: const Padding(
          padding: EdgeInsets.only(left: AppSpace.md),
          child: AppBackButton(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.xs,
                  AppSpace.lg,
                  AppSpace.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('New Analysis', style: context.text.headlineLarge),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      "Tell Anukul what you're training today.",
                      style: context.text.bodyLarge?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    const _SetupField(
                      label: 'Sport',
                      value: 'Wheelchair Racing',
                      icon: Icons.sports_score_outlined,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    const _SetupField(
                      label: 'Movement',
                      value: 'Wheelchair Propulsion',
                      icon: Icons.motion_photos_on_outlined,
                    ),
                    const SizedBox(height: AppSpace.sm),
                    const _SetupField(
                      label: 'Athlete profile',
                      value: 'Wheelchair Athlete',
                      icon: Icons.accessibility_new_rounded,
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    Text('Camera angle', style: context.text.titleLarge),
                    const SizedBox(height: AppSpace.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _AngleOption(
                            label: 'Side View',
                            icon: Icons.airline_seat_recline_normal_rounded,
                            selected: _angle == 'Side View',
                            onTap: () => setState(() => _angle = 'Side View'),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: _AngleOption(
                            label: 'Front View',
                            icon: Icons.person_outline_rounded,
                            selected: false,
                            comingSoon: true,
                            onTap: () => showFeatureSheet(
                              context,
                              title: 'Front View is coming soon',
                              description:
                                  'This prototype is tuned for side-view wheelchair propulsion. More camera angles will be added with the real analysis system.',
                              icon: Icons.view_in_ar_outlined,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xxl),
                    const _CameraGuidance(),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.md + MediaQuery.viewPaddingOf(context).bottom,
              ),
              decoration: const BoxDecoration(
                color: AppColors.cream,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0F123B31),
                    blurRadius: 20,
                    offset: Offset(0, -8),
                  ),
                ],
              ),
              child: AppButton(
                label: 'Continue to Camera',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => Navigator.push(
                  context,
                  appRoute(const CameraScreen(), immersive: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupField extends StatelessWidget {
  const _SetupField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      onTap: () => showFeatureSheet(
        context,
        title: value,
        description:
            'This is the supported selection for the first Anukul prototype.',
        icon: icon,
      ),
      semanticLabel: '$label, $value',
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: AppColors.forest),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.bodySmall),
                const SizedBox(height: 3),
                Text(value, style: context.text.titleMedium),
              ],
            ),
          ),
          const Icon(Icons.expand_more_rounded, color: AppColors.inkMuted),
        ],
      ),
    );
  }
}

class _AngleOption extends StatelessWidget {
  const _AngleOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.comingSoon = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool comingSoon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      semanticLabel: comingSoon ? '$label, coming soon' : '$label, selected',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        height: 118,
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: selected ? AppColors.forest : AppColors.paper,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: selected
              ? null
              : Border.all(color: AppColors.line.withValues(alpha: 0.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.mint : AppColors.inkMuted,
            ),
            const Spacer(),
            Text(
              label,
              style: context.text.titleMedium?.copyWith(
                color: selected ? AppColors.paper : AppColors.ink,
              ),
            ),
            if (comingSoon)
              Text(
                'Coming soon',
                style: context.text.bodySmall?.copyWith(fontSize: 11),
              ),
          ],
        ),
      ),
    );
  }
}

class _CameraGuidance extends StatelessWidget {
  const _CameraGuidance();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBD2),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.amber.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Color(0xFF83521C),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Set up for a clear view',
                    style: context.text.titleMedium),
                const SizedBox(height: AppSpace.xs),
                Text(
                  'Position your phone so your upper body and wheelchair remain fully visible throughout the movement.',
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.inkMuted,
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

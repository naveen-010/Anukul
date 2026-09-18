import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class DrillScreen extends StatelessWidget {
  const DrillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: AppColors.forestDeep,
            foregroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            leadingWidth: 72,
            leading: const Padding(
              padding: EdgeInsets.only(left: AppSpace.md),
              child: AppBackButton(dark: true),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.md),
                child: IconButton.filledTonal(
                  onPressed: () => showFeatureSheet(
                    context,
                    title: 'Save drill',
                    description:
                        'Saved drill collections will be available in a future prototype update.',
                    icon: Icons.bookmark_border_rounded,
                  ),
                  icon: const Icon(Icons.bookmark_border_rounded),
                  color: Colors.white,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black38,
                    minimumSize: const Size(48, 48),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/wheelchair_athlete.png',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.28),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x48081B17), Color(0xDC081B17)],
                        stops: [0.3, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: AppSpace.lg,
                    right: AppSpace.lg,
                    bottom: AppSpace.xl,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Wheelchair Propulsion',
                          style: context.text.bodySmall?.copyWith(
                            color: AppColors.mint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpace.xs),
                        Text(
                          'Smooth Push\nRecovery',
                          style: context.text.displayLarge?.copyWith(
                            color: AppColors.paper,
                            fontSize: 35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xxl,
              AppSpace.lg,
              AppSpace.xxxl,
            ),
            sliver: SliverList.list(
              children: [
                const Row(
                  children: [
                    _Fact(
                      icon: Icons.timer_outlined,
                      value: '6 min',
                      label: 'duration',
                    ),
                    SizedBox(width: AppSpace.sm),
                    _Fact(
                      icon: Icons.signal_cellular_alt_rounded,
                      value: 'Easy',
                      label: 'intensity',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xxl),
                Text('Why this helps', style: context.text.titleLarge),
                const SizedBox(height: AppSpace.sm),
                Text(
                  'Build a smoother transition between the push and recovery phases.',
                  style: context.text.bodyLarge?.copyWith(
                    color: AppColors.inkMuted,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                Text('How to perform', style: context.text.titleLarge),
                const SizedBox(height: AppSpace.md),
                const _DrillStep(
                  number: 1,
                  title: 'Relax the recovery',
                  description:
                      'Release tension as your hands move back toward the push rims.',
                ),
                const SizedBox(height: AppSpace.sm),
                const _DrillStep(
                  number: 2,
                  title: 'Control both shoulders',
                  description:
                      'Keep the shoulder line stable and the return path even.',
                ),
                const SizedBox(height: AppSpace.sm),
                const _DrillStep(
                  number: 3,
                  title: 'Repeat comfortably',
                  description:
                      'Use a pace you can maintain without forcing your range.',
                ),
                const SizedBox(height: AppSpace.xxl),
                AppCard(
                  color: AppColors.sageSoft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.health_and_safety_outlined,
                        color: AppColors.forest,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Text(
                          'Move within a comfortable range. Stop if you feel pain or unusual strain.',
                          style: context.text.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                AppButton(
                  label: 'Start Drill',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    showFeatureSheet(
                      context,
                      title: 'Guided drills are coming next',
                      description:
                          'Soon, Anukul will guide timing and repetitions while you practice. For now, use these steps at a comfortable pace.',
                      icon: Icons.play_circle_outline_rounded,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: AppColors.paper,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.forest, size: 22),
            const SizedBox(width: AppSpace.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: context.text.titleMedium),
                Text(label, style: context.text.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DrillStep extends StatelessWidget {
  const _DrillStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final int number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.forest,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$number',
              style: context.text.titleMedium?.copyWith(color: AppColors.paper),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleMedium),
                const SizedBox(height: 6),
                Text(description, style: context.text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

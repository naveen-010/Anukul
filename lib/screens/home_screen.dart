import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/mock_data.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'drill_screen.dart';
import 'results_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onProgress, super.key});

  final VoidCallback onProgress;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.lg,
              112,
            ),
            sliver: SliverList.list(
              children: [
                _HomeHeader(
                  onProfile: () => showFeatureSheet(
                    context,
                    title: 'Naveen',
                    description:
                        'Wheelchair racing athlete. Your full profile is available from the Profile tab.',
                    icon: Icons.person_rounded,
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                _AnalysisHero(
                  onTap: () => Navigator.push(
                    context,
                    appRoute(const SetupScreen()),
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Recent session'),
                const SizedBox(height: AppSpace.sm),
                _RecentSessionCard(
                  onTap: () => Navigator.push(
                    context,
                    appRoute(const ResultsScreen(result: MockData.result)),
                  ),
                ),
                const SizedBox(height: AppSpace.xxl),
                SectionTitle(
                  'Your week',
                  action: 'See progress',
                  onAction: onProgress,
                ),
                const SizedBox(height: AppSpace.sm),
                _WeekSummary(onTap: onProgress),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Recommended drill'),
                const SizedBox(height: AppSpace.sm),
                _DrillCard(
                  onTap: () => Navigator.push(
                    context,
                    appRoute(const DrillScreen()),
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

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onProfile});

  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning, Naveen',
                style: context.text.headlineMedium?.copyWith(fontSize: 25),
              ),
              const SizedBox(height: AppSpace.xxs),
              Text(
                "Ready for today's session?",
                style: context.text.bodyMedium?.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Semantics(
          label: 'Open Naveen profile preview',
          button: true,
          child: InkWell(
            onTap: onProfile,
            customBorder: const CircleBorder(),
            child: Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: AppColors.forest,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                'N',
                style: context.text.titleLarge?.copyWith(
                  color: AppColors.paper,
                  fontSize: 19,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnalysisHero extends StatelessWidget {
  const _AnalysisHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 282),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.forestDeep,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2B123B31),
            blurRadius: 30,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _HeroPainter())),
          Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Icon(
                    Icons.motion_photos_on_outlined,
                    color: AppColors.mint,
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                Text(
                  'Analyze your\nmovement',
                  style: context.text.displayLarge?.copyWith(
                    color: AppColors.paper,
                    fontSize: 34,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                SizedBox(
                  width: 235,
                  child: Text(
                    'Get movement insights from a short training video.',
                    style: context.text.bodyMedium?.copyWith(
                      color: AppColors.sageSoft,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                AppButton(
                  label: 'Start Analysis',
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    onTap();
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

class _HeroPainter extends CustomPainter {
  const _HeroPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 30;
    canvas.drawCircle(Offset(size.width * 1.02, size.height * 0.13), 92, ring);
    canvas.drawCircle(
      Offset(size.width * 0.86, size.height * 0.48),
      56,
      ring..strokeWidth = 18,
    );
    canvas.drawCircle(
      Offset(size.width * 0.99, size.height * 0.82),
      28,
      Paint()..color = AppColors.amber.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RecentSessionCard extends StatelessWidget {
  const _RecentSessionCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      semanticLabel: 'Open recent wheelchair propulsion result, score 82',
      child: Row(
        children: [
          const ScoreRing(score: 82, size: 92, animate: false),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wheelchair Propulsion', style: context.text.titleMedium),
                const SizedBox(height: AppSpace.xs),
                Row(
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      color: AppColors.success,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '+6% from previous session',
                        style: context.text.bodySmall?.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.forest,
                  size: 21,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.sageSoft,
      onTap: onTap,
      semanticLabel: 'Open weekly progress. Three sessions, average score 79.',
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: _WeekMetric(value: '3', label: 'sessions'),
              ),
              Container(width: 1, height: 42, color: AppColors.sage),
              const Expanded(
                child: _WeekMetric(value: '79', label: 'average score'),
              ),
              Container(width: 1, height: 42, color: AppColors.sage),
              const Expanded(
                child: _WeekMetric(value: '+8%', label: 'improvement'),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          SizedBox(
            height: 46,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final heights = <double>[18, 28, 23, 38, 30, 44, 34];
                final active = index == 3 || index == 5 || index == 6;
                return Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedContainer(
                      duration: Duration(milliseconds: 300 + index * 30),
                      width: 8,
                      height: heights[index],
                      decoration: BoxDecoration(
                        color: active ? AppColors.forest : AppColors.sage,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekMetric extends StatelessWidget {
  const _WeekMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: context.text.headlineMedium?.copyWith(
            color: AppColors.forestDeep,
            fontSize: 23,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}

class _DrillCard extends StatelessWidget {
  const _DrillCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: 'View Smooth Push Recovery drill',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.lg),
            ),
            child: SizedBox(
              height: 150,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/wheelchair_athlete.png',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, 0.35),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x7A0B2922)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Smooth Push Recovery',
                          style: context.text.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Build a smoother, more consistent recovery phase.',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.sageSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.forest,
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

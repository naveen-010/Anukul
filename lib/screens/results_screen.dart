import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'app_shell.dart';
import 'drill_screen.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    required this.result,
    this.fromAnalysis = false,
    super.key,
  });

  final AnalysisResult result;
  final bool fromAnalysis;

  void _close(BuildContext context) {
    if (fromAnalysis) {
      Navigator.of(context).pushAndRemoveUntil(
        appRoute(const AppShell()),
        (route) => false,
      );
    } else {
      Navigator.maybePop(context);
    }
  }

  void _openProgress(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      appRoute(const AppShell(initialIndex: 2)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AnukulScope.of(context);
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.cream.withValues(alpha: 0.96),
            surfaceTintColor: Colors.transparent,
            leadingWidth: 72,
            leading: Padding(
              padding: const EdgeInsets.only(left: AppSpace.md),
              child: IconButton.filledTonal(
                onPressed: () => _close(context),
                icon: Icon(fromAnalysis
                    ? Icons.close_rounded
                    : Icons.arrow_back_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.paper,
                  minimumSize: const Size(48, 48),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.md),
                child: IconButton.filledTonal(
                  onPressed: () => showFeatureSheet(
                    context,
                    title: 'Session details',
                    description:
                        'Side-view wheelchair propulsion analysis recorded today. All values in this prototype are sample data.',
                    icon: Icons.info_outline_rounded,
                  ),
                  icon: const Icon(Icons.more_horiz_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.paper,
                    minimumSize: const Size(48, 48),
                  ),
                ),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              AppSpace.xxxl,
            ),
            sliver: SliverList.list(
              children: [
                Text('Session Analysis', style: context.text.headlineLarge),
                const SizedBox(height: 5),
                Text(
                  result.title,
                  style: context.text.bodyLarge?.copyWith(
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                _ScoreHero(result: result),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Movement tracking'),
                const SizedBox(height: AppSpace.sm),
                const _MovementMedia(),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Movement metrics'),
                const SizedBox(height: AppSpace.sm),
                _MetricsPanel(metrics: result.metrics),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Technique insight'),
                const SizedBox(height: AppSpace.sm),
                _InsightCard(text: result.techniqueInsight),
                const SizedBox(height: AppSpace.lg),
                _FocusCard(text: result.recommendation),
                const SizedBox(height: AppSpace.xl),
                AppButton(
                  label: 'View Recommended Drill',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () => Navigator.push(
                    context,
                    appRoute(const DrillScreen()),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                AppButton(
                  label:
                      appState.sessionSaved ? 'View Progress' : 'Save Session',
                  icon: appState.sessionSaved
                      ? Icons.show_chart_rounded
                      : Icons.bookmark_add_outlined,
                  variant: AppButtonVariant.tonal,
                  onPressed: () {
                    if (appState.sessionSaved) {
                      _openProgress(context);
                      return;
                    }
                    appState.saveSession();
                    HapticFeedback.mediumImpact();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.mint,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                                child: Text('Session saved to your progress')),
                          ],
                        ),
                        action: SnackBarAction(
                          label: 'VIEW',
                          textColor: AppColors.mint,
                          onPressed: () => _openProgress(context),
                        ),
                      ),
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

class _ScoreHero extends StatelessWidget {
  const _ScoreHero({required this.result});

  final AnalysisResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.forestDeep,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25123B31),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          ScoreRing(score: result.overallScore, size: 142, dark: true),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Strong, consistent session',
                  style: context.text.titleLarge?.copyWith(
                    color: AppColors.paper,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: AppColors.mint,
                        size: 17,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          result.comparison,
                          style: context.text.bodySmall?.copyWith(
                            color: AppColors.mint,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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

class _MovementMedia extends StatefulWidget {
  const _MovementMedia();

  @override
  State<_MovementMedia> createState() => _MovementMediaState();
}

class _MovementMediaState extends State<_MovementMedia> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _playing = !_playing);
      },
      semanticLabel: _playing
          ? 'Pause movement tracking preview'
          : 'Play movement tracking preview',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: AspectRatio(
          aspectRatio: 1.2,
          child: Stack(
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
                    colors: [Color(0x22000000), Color(0x8F081B17)],
                    stops: [0.5, 1],
                  ),
                ),
              ),
              const TrackingOverlay(),
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: AppColors.paper.withValues(alpha: 0.92),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: AppColors.forest,
                    size: 32,
                  ),
                ),
              ),
              Positioned(
                left: AppSpace.md,
                right: AppSpace.md,
                bottom: AppSpace.md,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _playing ? 'TRACKING PREVIEW' : 'TAP TO PREVIEW',
                          style: context.text.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            fontSize: 10,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '00:06',
                          style: context.text.bodySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: _playing ? 0.68 : 0.22,
                        minHeight: 4,
                        backgroundColor: Colors.white24,
                        color: AppColors.mint,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricsPanel extends StatelessWidget {
  const _MetricsPanel({required this.metrics});

  final List<AnalysisMetric> metrics;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: List.generate(metrics.length, (index) {
          final metric = metrics[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == metrics.length - 1 ? 0 : AppSpace.lg,
            ),
            child: _MetricRow(metric: metric, index: index),
          );
        }),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.metric, required this.index});

  final AnalysisMetric metric;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: index.isEven
                ? AppColors.sageSoft
                : AppColors.amber.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(
            index < 2 ? Icons.architecture_rounded : Icons.sync_rounded,
            color: AppColors.forest,
            size: 21,
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(metric.label, style: context.text.bodyMedium),
                  ),
                  Text(
                    metric.value,
                    style: context.text.titleLarge?.copyWith(
                      color: AppColors.forestDeep,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    Container(
                      height: 3,
                      width: constraints.maxWidth,
                      color: AppColors.line,
                    ),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 650 + index * 100),
                      curve: Curves.easeOutCubic,
                      height: 3,
                      width: constraints.maxWidth * metric.normalizedValue,
                      color: AppColors.forest,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.sageSoft,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_rounded, color: AppColors.forest),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              text,
              style: context.text.bodyLarge?.copyWith(height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBD2),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FOCUS NEXT',
            style: context.text.bodySmall?.copyWith(
              color: const Color(0xFF83521C),
              letterSpacing: 1.1,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(text, style: context.text.bodyLarge),
        ],
      ),
    );
  }
}

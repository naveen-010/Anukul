import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'results_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _range = 'Last 4 Weeks';

  Future<void> _selectRange() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Progress range', style: context.text.headlineMedium),
            const SizedBox(height: AppSpace.md),
            for (final range in ['Last 4 Weeks', 'Last 3 Months', 'All Time'])
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 56,
                title: Text(range),
                trailing: _range == range
                    ? const Icon(Icons.check_rounded, color: AppColors.forest)
                    : null,
                onTap: () => Navigator.pop(context, range),
              ),
          ],
        ),
      ),
    );
    if (value != null && mounted) setState(() => _range = value);
  }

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
              AppSpace.lg,
              AppSpace.lg,
              112,
            ),
            sliver: SliverList.list(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        'Your Progress',
                        style: context.text.headlineLarge,
                      ),
                    ),
                    PressableScale(
                      onTap: _selectRange,
                      semanticLabel: 'Select progress range, currently $_range',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.sm,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _range,
                              style: context.text.bodySmall?.copyWith(
                                color: AppColors.forest,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.expand_more_rounded,
                              size: 18,
                              color: AppColors.forest,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xxl),
                _ScoreTrend(range: _range),
                const SizedBox(height: AppSpace.lg),
                const _SupportingMetrics(),
                const SizedBox(height: AppSpace.xxl),
                const SectionTitle('Recent history'),
                const SizedBox(height: AppSpace.sm),
                _HistoryList(
                  onOpen: (date, score) {
                    final result = AnalysisResult(
                      id: 'history-$score',
                      title: MockData.result.title,
                      dateLabel: date,
                      overallScore: score,
                      comparison: score >= 82
                          ? '+6% vs last session'
                          : '+${(score - 70).clamp(1, 8)}% over baseline',
                      metrics: MockData.result.metrics,
                      techniqueInsight: MockData.result.techniqueInsight,
                      recommendation: MockData.result.recommendation,
                    );
                    Navigator.push(
                      context,
                      appRoute(ResultsScreen(result: result)),
                    );
                  },
                ),
                const SizedBox(height: AppSpace.xl),
                AppCard(
                  color: AppColors.sageSoft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.insights_rounded,
                        color: AppColors.forest,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your strongest month yet',
                              style: context.text.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your movement score has improved steadily across the last four sessions.',
                              style: context.text.bodySmall,
                            ),
                          ],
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

class _ScoreTrend extends StatelessWidget {
  const _ScoreTrend({required this.range});

  final String range;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MOVEMENT SCORE',
                      style: context.text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '82',
                          style:
                              context.text.displayLarge?.copyWith(fontSize: 46),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(
                            '+14 points',
                            style: context.text.bodySmall?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.sageSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  color: AppColors.forest,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          const ProgressChart(points: MockData.progress),
        ],
      ),
    );
  }
}

class _SupportingMetrics extends StatelessWidget {
  const _SupportingMetrics();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Container(
            height: 132,
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consistency',
                  style:
                      context.text.bodySmall?.copyWith(color: AppColors.sage),
                ),
                const Spacer(),
                Text(
                  '81%',
                  style: context.text.headlineLarge?.copyWith(
                    color: AppColors.paper,
                  ),
                ),
                Text(
                  'up from 72%',
                  style:
                      context.text.bodySmall?.copyWith(color: AppColors.mint),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          flex: 5,
          child: Container(
            height: 132,
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBD2),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sessions', style: context.text.bodySmall),
                const Spacer(),
                Text('8', style: context.text.headlineLarge),
                Text('completed', style: context.text.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.onOpen});

  final void Function(String date, int score) onOpen;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: List.generate(MockData.history.length, (index) {
          final item = MockData.history[index];
          return InkWell(
            onTap: () => onOpen(item.date, item.score),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: index == 0 || index == MockData.history.length - 1
                    ? AppSpace.xs
                    : AppSpace.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.date, style: context.text.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Wheelchair Propulsion',
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${item.score}',
                    style: context.text.headlineMedium?.copyWith(
                      color: AppColors.forest,
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 15,
                    color: AppColors.inkMuted,
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

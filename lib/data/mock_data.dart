import '../models/analysis_result.dart';

abstract final class MockData {
  static const result = AnalysisResult(
    id: 'propulsion-2026-09-18',
    title: 'Wheelchair Propulsion',
    dateLabel: 'Today',
    overallScore: 82,
    comparison: '+6% vs last session',
    metrics: [
      AnalysisMetric(
        label: 'Elbow extension',
        value: '112°',
        normalizedValue: 0.78,
      ),
      AnalysisMetric(
        label: 'Shoulder range',
        value: '67°',
        normalizedValue: 0.67,
      ),
      AnalysisMetric(
        label: 'Push consistency',
        value: '81%',
        normalizedValue: 0.81,
      ),
      AnalysisMetric(
        label: 'Push symmetry',
        value: '86%',
        normalizedValue: 0.86,
      ),
    ],
    techniqueInsight:
        'Your propulsion cycle is generally consistent. Your right elbow begins extending slightly earlier during the push phase than your left.',
    recommendation:
        'Try maintaining a smoother recovery phase between consecutive pushes.',
  );

  static const progress = <ProgressPoint>[
    ProgressPoint('Aug 29', 68),
    ProgressPoint('Sep 8', 73),
    ProgressPoint('Sep 12', 77),
    ProgressPoint('Today', 82),
  ];

  static const history = <({String date, int score})>[
    (date: 'Today', score: 82),
    (date: 'Sep 15', score: 78),
    (date: 'Sep 12', score: 77),
    (date: 'Sep 8', score: 73),
  ];
}

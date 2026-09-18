class AnalysisMetric {
  const AnalysisMetric({
    required this.label,
    required this.value,
    required this.normalizedValue,
  });

  final String label;
  final String value;
  final double normalizedValue;
}

class AnalysisResult {
  const AnalysisResult({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.overallScore,
    required this.comparison,
    required this.metrics,
    required this.techniqueInsight,
    required this.recommendation,
  });

  final String id;
  final String title;
  final String dateLabel;
  final int overallScore;
  final String comparison;
  final List<AnalysisMetric> metrics;
  final String techniqueInsight;
  final String recommendation;
}

class ProgressPoint {
  const ProgressPoint(this.label, this.score);

  final String label;
  final int score;
}

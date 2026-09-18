import '../data/mock_data.dart';
import '../models/analysis_result.dart';

abstract interface class AnalysisService {
  Stream<AnalysisProgress> analyzeMockVideo();
}

class AnalysisProgress {
  const AnalysisProgress({
    required this.progress,
    required this.stageIndex,
    this.result,
  });

  final double progress;
  final int stageIndex;
  final AnalysisResult? result;
}

class MockAnalysisService implements AnalysisService {
  @override
  Stream<AnalysisProgress> analyzeMockVideo() async* {
    const checkpoints = <({double progress, int stage})>[
      (progress: 0.18, stage: 0),
      (progress: 0.43, stage: 1),
      (progress: 0.71, stage: 2),
      (progress: 0.92, stage: 3),
    ];

    for (final checkpoint in checkpoints) {
      await Future<void>.delayed(const Duration(milliseconds: 720));
      yield AnalysisProgress(
        progress: checkpoint.progress,
        stageIndex: checkpoint.stage,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 500));
    yield const AnalysisProgress(
      progress: 1,
      stageIndex: 3,
      result: MockData.result,
    );
  }
}

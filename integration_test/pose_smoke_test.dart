import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:anukul/services/analysis_service.dart';

/// Supply a local 5–25 second human video already copied into the app's cache.
/// This verifies Android decoding + model execution, not sports accuracy.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const path = String.fromEnvironment('POSE_TEST_VIDEO');
  testWidgets('bundled MediaPipe model processes a real video on Android',
      (tester) async {
    expect(path, isNotEmpty,
        reason:
            'Pass --dart-define=POSE_TEST_VIDEO=/data/user/0/com.anukul.app/cache/pose-smoke.mp4');
    final service = MediaPipeAnalysisService();
    final updates = <double>[];
    final subscription = service.progress.listen(updates.add);
    try {
      final result = await service.analyze(path);
      expect(result.frames.length, greaterThanOrEqualTo(50));
      expect(result.width, greaterThan(0));
      expect(result.height, greaterThan(0));
      expect(result.frames.where((f) => f.people == 1 && f.points.length == 33),
          isNotEmpty);
      expect(updates, isNotEmpty);
      expect(updates.last, closeTo(1, .02));
    } finally {
      await subscription.cancel();
    }
  });
  testWidgets('invalid file returns a handled analysis error', (tester) async {
    await expectLater(MediaPipeAnalysisService().analyze('/not-a-video.mp4'),
        throwsA(isA<AnalysisException>()));
  });
}

import 'dart:math' as math;
import 'package:anukul/app_state.dart';
import 'package:anukul/models/analysis_result.dart';
import 'package:anukul/services/analysis_service.dart';
import 'package:anukul/services/propulsion_analyzer.dart';
import 'package:flutter_test/flutter_test.dart';

PoseVideo signal(
    {int duration = 12000,
    bool blank = false,
    bool still = false,
    int people = 1,
    double confidence = 1,
    int gapEvery = 0}) {
  final frames = <PoseFrame>[];
  for (var ms = 0; ms < duration; ms += 100) {
    final angle = (still ? 110 : 110 + 35 * math.cos(ms / 1500 * 2 * math.pi)) *
        math.pi /
        180;
    final points = List.generate(33, (_) => const PosePoint(0, 0, 0, 0));
    // Pixel-correct coordinates in a non-square 640×360 frame.
    points[12] = PosePoint(.5, 100 / 360, confidence, confidence);
    points[14] = PosePoint(.5, 200 / 360, confidence, confidence);
    points[16] = PosePoint((320 + 90 * math.sin(angle)) / 640,
        (200 - 90 * math.cos(angle)) / 360, confidence, confidence);
    final missing = blank || gapEvery > 0 && ms ~/ 100 % gapEvery == 0;
    frames.add(PoseFrame(
        ms: ms, people: missing ? 0 : people, points: missing ? [] : points));
  }
  return PoseVideo(
      durationMs: duration, width: 640, height: 360, frames: frames);
}

AnalysisResult measure(PoseVideo video,
        {MovementProfile profile = const MovementProfile(),
        AnalysisResult? reference,
        bool isReference = false}) =>
    PropulsionAnalyzer().measure(
        video: video,
        path: '/test/video.mp4',
        profile: profile,
        isReference: isReference,
        reference: reference);

void main() {
  test('measures actual angles and cycles without needing leg landmarks', () {
    final r = measure(signal());
    expect(r.minElbow, closeTo(76, 2));
    expect(r.maxElbow, closeTo(145, 2));
    expect(r.coverage, 1);
    expect(r.cycles, inInclusiveRange(6, 8));
    expect(r.cycleVariation, lessThan(5));
  });
  test('corrects normalized coordinates for image aspect ratio', () {
    final frame = signal(still: true).frames.first;
    expect(
        PropulsionAnalyzer.elbowAngle(frame, const MovementProfile(), 640, 360),
        closeTo(110, .001));
  });
  test('blank footage fails instead of returning a canned result', () {
    expect(
        () => measure(signal(blank: true)), throwsA(isA<AnalysisException>()));
  });
  test('low visibility or missing arm does not imply anatomy', () {
    expect(() => measure(signal(confidence: .3)),
        throwsA(isA<AnalysisException>()));
    expect(
        () => measure(signal(),
            profile: const MovementProfile(side: ArmSide.left)),
        throwsA(isA<AnalysisException>()));
  });
  test('multiple people cannot silently become a different athlete', () {
    expect(() => measure(signal(people: 2)), throwsA(isA<AnalysisException>()));
  });
  test('no movement and too-short videos are rejected', () {
    expect(
        () => measure(signal(still: true)), throwsA(isA<AnalysisException>()));
    expect(() => measure(signal(duration: 3000)),
        throwsA(isA<AnalysisException>()));
  });
  test('tracking gaps cannot be connected into invented cycles', () {
    expect(
        () => measure(signal(gapEvery: 4)), throwsA(isA<AnalysisException>()));
  });
  test('unsupported selected arm is not measured', () {
    expect(
        () => measure(signal(),
            profile:
                const MovementProfile(armMovement: ArmMovement.notTrackable)),
        throwsA(isA<AnalysisException>()));
  });
  test('reference comparison only applies to matching movement setups', () {
    final reference = measure(signal(), isReference: true);
    final same = measure(signal(), reference: reference);
    final changed = measure(signal(),
        profile: const MovementProfile(trunkSupport: true),
        reference: reference);
    expect(same.referenceMax, reference.maxElbow);
    expect(changed.referenceMax, isNull);
    expect(PropulsionAnalyzer.comparison(same),
        contains('no instruction to increase'));
  });
  test('result serialization retains real landmarks and reference', () {
    final r = measure(signal());
    final copy = AnalysisResult.fromJson(r.toJson());
    expect(copy.rangeLabel, r.rangeLabel);
    expect(copy.pose.frames.length, r.pose.frames.length);
    expect(copy.profile.signature, r.profile.signature);
  });
  test('saving is idempotent and changing setup invalidates reference',
      () async {
    final state = AnukulState();
    final r = measure(signal(), isReference: true);
    await state.save(r);
    expect(state.calibrated, isTrue);
    final session = measure(signal(), reference: r);
    await state.save(session);
    await state.save(session);
    expect(state.sessions.length, 1);
    await state.setProfile(const MovementProfile(trunkSupport: true));
    expect(state.calibrated, isFalse);
    expect(state.sessions.length, 1);
    await state.clear();
    expect(state.sessions, isEmpty);
    state.dispose();
  });
}

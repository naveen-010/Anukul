import 'dart:math' as math;
import '../models/analysis_result.dart';
import 'analysis_service.dart';

/// Image-plane estimates, not anatomical ROM, joint load, or technique scores.
class PropulsionAnalyzer {
  static double? elbowAngle(
      PoseFrame frame, MovementProfile profile, int width, int height) {
    if (frame.people != 1 ||
        frame.points.length != 33 ||
        width <= 0 ||
        height <= 0) {
      return null;
    }
    final p = profile.landmarks.map((i) => frame.points[i]).toList();
    if (p.any((point) => !point.reliable)) return null;
    final ax = (p[0].x - p[1].x) * width, ay = (p[0].y - p[1].y) * height;
    final bx = (p[2].x - p[1].x) * width, by = (p[2].y - p[1].y) * height;
    final a = math.sqrt(ax * ax + ay * ay), b = math.sqrt(bx * bx + by * by);
    if (a < 8 || b < 8) return null;
    return math.acos(((ax * bx + ay * by) / (a * b)).clamp(-1, 1)) *
        180 /
        math.pi;
  }

  AnalysisResult measure(
      {required PoseVideo video,
      required String path,
      required MovementProfile profile,
      required bool isReference,
      AnalysisResult? reference}) {
    if (!profile.supported) {
      throw const AnalysisException(
          'This version needs a visible shoulder, elbow and wrist on the selected side. It cannot yet measure this movement setup.');
    }
    if (video.durationMs < 5000 || video.frames.isEmpty) {
      throw const AnalysisException('Record at least 5 seconds of movement.');
    }
    final angles = video.frames
        .map((f) => elbowAngle(f, profile, video.width, video.height))
        .toList();
    final valid = angles.whereType<double>().toList()..sort();
    final coverage = valid.length / angles.length;
    if (coverage < .7 || valid.length < 35) {
      throw AnalysisException(
          'Your ${profile.sideLabel.toLowerCase()} shoulder, elbow and wrist were clear in only ${(coverage * 100).round()}% of frames. Keep one person in view, place the camera on your ${profile.sideLabel.toLowerCase()} side and keep all three joints visible.');
    }
    double percentile(double q) => valid[((valid.length - 1) * q).round()];
    final low = percentile(.05), high = percentile(.95);
    if (high - low < 12) {
      throw const AnalysisException(
          'Not enough repeated elbow movement was visible. Try several comfortable propulsion strokes, keeping the phone still. Do not force a larger movement.');
    }
    // Hysteretic low→high→low cycles; gaps reset detection. This does not identify
    // wheel contact. Thresholds are prototype signal heuristics, not clinical ones.
    final lower = low + (high - low) * .3, upper = low + (high - low) * .7;
    int phase = 0;
    int? start;
    final intervals = <double>[];
    for (var i = 1; i < angles.length - 1; i++) {
      if (angles[i - 1] == null ||
          angles[i] == null ||
          angles[i + 1] == null ||
          video.frames[i + 1].ms - video.frames[i - 1].ms > 250) {
        phase = 0;
        start = null;
        continue;
      }
      final value = (angles[i - 1]! + angles[i]! + angles[i + 1]!) / 3;
      final time = video.frames[i].ms;
      if (phase == 0 && value < lower) {
        phase = 1;
        start = time;
      } else if (phase == 1 && value > upper) {
        phase = 2;
      } else if (phase == 2 && value < lower) {
        final seconds = (time - start!) / 1000;
        if (seconds >= .5 && seconds <= 5) intervals.add(seconds);
        phase = 1;
        start = time;
      }
    }
    if (intervals.length < 2) {
      throw const AnalysisException(
          'We could not identify enough repeated elbow cycles. Record 10–20 seconds of several comfortable strokes, with the entire visible arm in frame.');
    }
    double? variation;
    if (intervals.length >= 4 && coverage >= .85) {
      final mean = intervals.reduce((a, b) => a + b) / intervals.length;
      final variance =
          intervals.map((v) => math.pow(v - mean, 2)).reduce((a, b) => a + b) /
              intervals.length;
      variation = math.sqrt(variance) / mean * 100;
    }
    final matched = reference?.profile.signature == profile.signature;
    final now = DateTime.now();
    return AnalysisResult(
        id: now.microsecondsSinceEpoch.toString(),
        createdAt: now,
        profile: profile,
        videoPath: path,
        pose: video,
        coverage: coverage,
        minElbow: low,
        maxElbow: high,
        cycles: intervals.length,
        cycleVariation: variation,
        isReference: isReference,
        referenceMin: matched ? reference?.minElbow : null,
        referenceMax: matched ? reference?.maxElbow : null);
  }

  static String comparison(AnalysisResult r) {
    if (r.referenceMin == null) {
      return 'This is your starting reference, not a target to exceed.';
    }
    final outside =
        r.minElbow < r.referenceMin! - 8 || r.maxElbow > r.referenceMax! + 8;
    return outside
        ? 'Your observed elbow range differs from your reference. Check camera position and pace before interpreting this change. More movement is not automatically better.'
        : 'Your observed elbow range is close to your own reference. There is no instruction to increase your range.';
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/analysis_result.dart';

abstract interface class AnalysisService {
  Stream<double> get progress;
  Future<PoseVideo> analyze(String videoPath);
  Future<void> cancel();
}

class MediaPipeAnalysisService implements AnalysisService {
  static const _channel = MethodChannel('anukul/pose');
  static const _events = EventChannel('anukul/pose_progress');
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  Stream<double> get progress =>
      _events.receiveBroadcastStream().map((v) => (v as num).toDouble());
  @override
  Future<PoseVideo> analyze(String videoPath) async {
    if (!supported) {
      throw const AnalysisException(
          'Real video analysis runs in the Android app. Install the APK to record or import a clip.');
    }
    try {
      final result = await _channel
          .invokeMapMethod<dynamic, dynamic>('analyze', {'path': videoPath});
      if (result == null) {
        throw const AnalysisException(
            'No analysis was returned. Please try again.');
      }
      return PoseVideo.fromJson(result);
    } on PlatformException catch (e) {
      throw AnalysisException(
          e.message ?? 'Video analysis failed. Try another recording.');
    }
  }

  @override
  Future<void> cancel() async {
    if (supported) await _channel.invokeMethod<void>('cancel');
  }
}

class AnalysisException implements Exception {
  const AnalysisException(this.message);
  final String message;
  @override
  String toString() => message;
}

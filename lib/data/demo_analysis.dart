import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/analysis_result.dart';

/// A fixed, precomputed fixture. Deliberately accepts no user-video argument.
class DemoAnalysis {
  DemoAnalysis(this.source, this.pose, this.metrics);
  static const videoAsset = 'assets/demo/wheelchair_badminton.mp4';
  final String source;
  final PoseVideo pose;
  final Map<String, dynamic> metrics;
  static Future<DemoAnalysis> load() async {
    final json = jsonDecode(await rootBundle.loadString(
        'assets/demo/wheelchair_badminton.json')) as Map<String, dynamic>;
    return DemoAnalysis(
        json['source'] as String,
        PoseVideo.fromJson(json['pose'] as Map),
        json['metrics'] as Map<String, dynamic>);
  }

  String elbowRange(String side) {
    final value = metrics['${side}Elbow'] as Map<String, dynamic>?;
    return value == null || (value['coverage'] as num) < .7
        ? 'Limited visibility'
        : '${(value['low'] as num).round()}–${(value['high'] as num).round()}°';
  }

  String elbowCoverage(String side) {
    final value = metrics['${side}Elbow'] as Map<String, dynamic>?;
    return value == null
        ? 'No clear arm samples'
        : '${((value['coverage'] as num) * 100).round()}% usable arm samples';
  }
}

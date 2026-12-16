enum ArmSide { left, right }

enum ArmMovement { comfortable, limited, notTrackable }

class MovementProfile {
  const MovementProfile(
      {this.side = ArmSide.right,
      this.armMovement = ArmMovement.comfortable,
      this.trunkSupport = false,
      this.equipment = 'Manual wheelchair'});
  final ArmSide side;
  final ArmMovement armMovement;
  final bool trunkSupport;
  final String equipment;
  String get sideLabel => side == ArmSide.right ? 'Right' : 'Left';
  String get signature =>
      '${side.name}:${armMovement.name}:$trunkSupport:$equipment';
  bool get supported => armMovement != ArmMovement.notTrackable;
  List<int> get landmarks =>
      side == ArmSide.right ? [12, 14, 16] : [11, 13, 15];
  Map<String, dynamic> toJson() => {
        'side': side.name,
        'armMovement': armMovement.name,
        'trunkSupport': trunkSupport,
        'equipment': equipment
      };
  factory MovementProfile.fromJson(Map<String, dynamic> json) =>
      MovementProfile(
        side: ArmSide.values.byName(json['side'] as String),
        armMovement: ArmMovement.values.byName(json['armMovement'] as String),
        trunkSupport: json['trunkSupport'] as bool,
        equipment: json['equipment'] as String,
      );
}

class PosePoint {
  const PosePoint(this.x, this.y, this.visibility, this.presence);
  final double x, y, visibility, presence;
  bool get reliable =>
      x.isFinite &&
      y.isFinite &&
      x >= 0 &&
      x <= 1 &&
      y >= 0 &&
      y <= 1 &&
      visibility >= 0.65 &&
      presence >= 0.65;
  List<double> toJson() => [x, y, visibility, presence];
  factory PosePoint.fromJson(List<dynamic> p) => PosePoint(
      (p[0] as num).toDouble(),
      (p[1] as num).toDouble(),
      (p[2] as num).toDouble(),
      (p[3] as num).toDouble());
}

class PoseFrame {
  const PoseFrame(
      {required this.ms, required this.people, required this.points});
  final int ms, people;
  final List<PosePoint> points;
  Map<String, dynamic> toJson() => {
        'ms': ms,
        'people': people,
        'points': points.map((p) => p.toJson()).toList()
      };
  factory PoseFrame.fromJson(Map<dynamic, dynamic> j) => PoseFrame(
      ms: (j['ms'] as num).toInt(),
      people: j['people'] as int,
      points: (j['points'] as List)
          .map((p) => PosePoint.fromJson(p as List))
          .toList());
}

class PoseVideo {
  const PoseVideo(
      {required this.durationMs,
      required this.width,
      required this.height,
      required this.frames});
  final int durationMs, width, height;
  final List<PoseFrame> frames;
  Map<String, dynamic> toJson() => {
        'durationMs': durationMs,
        'width': width,
        'height': height,
        'frames': frames.map((f) => f.toJson()).toList()
      };
  factory PoseVideo.fromJson(Map<dynamic, dynamic> j) => PoseVideo(
      durationMs: (j['durationMs'] as num).toInt(),
      width: j['width'] as int,
      height: j['height'] as int,
      frames: (j['frames'] as List)
          .map((f) => PoseFrame.fromJson(f as Map))
          .toList());
}

class AnalysisResult {
  const AnalysisResult(
      {required this.id,
      required this.createdAt,
      required this.profile,
      required this.videoPath,
      required this.pose,
      required this.coverage,
      required this.minElbow,
      required this.maxElbow,
      required this.cycles,
      required this.cycleVariation,
      this.referenceMin,
      this.referenceMax,
      this.isReference = false});
  final String id, videoPath;
  final DateTime createdAt;
  final MovementProfile profile;
  final PoseVideo pose;
  final double coverage, minElbow, maxElbow;
  final int cycles;
  final double? cycleVariation, referenceMin, referenceMax;
  final bool isReference;
  double get excursion => maxElbow - minElbow;
  String get rangeLabel => '${minElbow.round()}–${maxElbow.round()}°';
  String get dateLabel =>
      '${createdAt.day}/${createdAt.month} · ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  AnalysisResult withVideoPath(String path) => AnalysisResult(
      id: id,
      createdAt: createdAt,
      profile: profile,
      videoPath: path,
      pose: pose,
      coverage: coverage,
      minElbow: minElbow,
      maxElbow: maxElbow,
      cycles: cycles,
      cycleVariation: cycleVariation,
      referenceMin: referenceMin,
      referenceMax: referenceMax,
      isReference: isReference);
  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'profile': profile.toJson(),
        'videoPath': videoPath,
        'pose': pose.toJson(),
        'coverage': coverage,
        'minElbow': minElbow,
        'maxElbow': maxElbow,
        'cycles': cycles,
        'cycleVariation': cycleVariation,
        'referenceMin': referenceMin,
        'referenceMax': referenceMax,
        'isReference': isReference
      };
  factory AnalysisResult.fromJson(Map<String, dynamic> j) => AnalysisResult(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        profile: MovementProfile.fromJson(j['profile'] as Map<String, dynamic>),
        videoPath: j['videoPath'] as String,
        pose: PoseVideo.fromJson(j['pose'] as Map),
        coverage: (j['coverage'] as num).toDouble(),
        minElbow: (j['minElbow'] as num).toDouble(),
        maxElbow: (j['maxElbow'] as num).toDouble(),
        cycles: j['cycles'] as int,
        cycleVariation: (j['cycleVariation'] as num?)?.toDouble(),
        referenceMin: (j['referenceMin'] as num?)?.toDouble(),
        referenceMax: (j['referenceMax'] as num?)?.toDouble(),
        isReference: j['isReference'] as bool,
      );
}

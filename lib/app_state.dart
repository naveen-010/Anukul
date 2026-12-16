import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'models/analysis_result.dart';
import 'models/athlete_classification.dart';

class AnukulState extends ChangeNotifier {
  MovementProfile profile = const MovementProfile();
  AthleteClassification classification = const AthleteClassification();
  AnalysisResult? reference;
  final List<AnalysisResult> _sessions = [];
  Directory? _directory;
  String? storageWarning;
  List<AnalysisResult> get sessions => List.unmodifiable(_sessions);
  bool hasSaved(String id) =>
      reference?.id == id || _sessions.any((s) => s.id == id);
  bool get calibrated => reference?.profile.signature == profile.signature;

  Future<void> load() async {
    if (kIsWeb) return;
    try {
      final root = await getApplicationDocumentsDirectory();
      _directory =
          await Directory('${root.path}/anukul').create(recursive: true);
      final file = File('${_directory!.path}/state.json');
      if (!await file.exists()) return;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      profile =
          MovementProfile.fromJson(data['profile'] as Map<String, dynamic>);
      classification = AthleteClassification.fromJson(
          data['classification'] as Map<String, dynamic>? ?? {});
      reference = data['reference'] == null
          ? null
          : AnalysisResult.fromJson(data['reference'] as Map<String, dynamic>);
      _sessions.addAll((data['sessions'] as List)
          .map((s) => AnalysisResult.fromJson(s as Map<String, dynamic>)));
    } catch (_) {
      storageWarning =
          'Saved data could not be loaded. Your existing files have not been deleted.';
    }
  }

  Future<void> _write(MovementProfile nextProfile,
      AnalysisResult? nextReference, List<AnalysisResult> nextSessions,
      {AthleteClassification? nextClassification}) async {
    if (storageWarning != null) {
      throw StateError(
          'Storage could not be loaded. Restart the app or clear local data in Profile.');
    }
    if (_directory == null) return; // In-memory widget tests and web preview.
    final temporary = File('${_directory!.path}/state.tmp');
    await temporary.writeAsString(
        jsonEncode({
          'version': 1,
          'profile': nextProfile.toJson(),
          'classification': (nextClassification ?? classification).toJson(),
          'reference': nextReference?.toJson(),
          'sessions': nextSessions.map((s) => s.toJson()).toList()
        }),
        flush: true);
    await temporary.rename('${_directory!.path}/state.json');
  }

  Future<void> setProfile(MovementProfile value) async {
    final nextReference =
        value.signature == profile.signature ? reference : null;
    await _write(value, nextReference, _sessions);
    profile = value;
    reference = nextReference;
    notifyListeners();
  }

  Future<void> setClassification(AthleteClassification value) async {
    final next = AthleteClassification.fromJson(value.toJson());
    await _write(profile, reference, _sessions, nextClassification: next);
    classification = next;
    notifyListeners();
  }

  Future<AnalysisResult> save(AnalysisResult result) async {
    if (hasSaved(result.id)) {
      return reference?.id == result.id
          ? reference!
          : _sessions.firstWhere((s) => s.id == result.id);
    }
    var saved = result;
    if (_directory != null) {
      final target = '${_directory!.path}/${result.id}.mp4';
      await File(result.videoPath).copy(target);
      saved = result.withVideoPath(target);
    }
    final nextReference = result.isReference ? saved : reference;
    final nextSessions = result.isReference ? _sessions : [saved, ..._sessions];
    await _write(result.profile, nextReference, nextSessions);
    profile = result.profile;
    reference = nextReference;
    if (!result.isReference) _sessions.insert(0, saved);
    notifyListeners();
    return saved;
  }

  Future<void> clear() async {
    // Only app-owned recordings/metadata, never the original gallery files.
    if (_directory != null && await _directory!.exists()) {
      await _directory!.delete(recursive: true);
      await _directory!.create();
    }
    reference = null;
    _sessions.clear();
    profile = const MovementProfile();
    classification = const AthleteClassification();
    storageWarning = null;
    notifyListeners();
  }
}

class AnukulScope extends InheritedNotifier<AnukulState> {
  const AnukulScope(
      {required AnukulState state, required super.child, super.key})
      : super(notifier: state);
  static AnukulState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AnukulScope>()!.notifier!;
}

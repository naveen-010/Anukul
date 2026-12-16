import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_state.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../services/propulsion_analyzer.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import '../widgets/video_review.dart';
import 'app_shell.dart';
import 'setup_screen.dart';
import 'drill_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen(
      {required this.result, this.fromAnalysis = false, super.key});
  final AnalysisResult result;
  final bool fromAnalysis;
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _saving = false;
  late AnalysisResult _result = widget.result;
  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final saved = await AnukulScope.of(context).save(_result);
      if (!mounted) return;
      setState(() => _result = saved);
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_result.isReference
              ? 'Your personal reference is ready.'
              : 'Session saved on this device.')));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not save. Check device storage and try again.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _home(int tab) => Navigator.pushAndRemoveUntil(
      context, appRoute(AppShell(initialIndex: tab)), (_) => false);
  @override
  Widget build(BuildContext context) {
    final r = _result;
    final saved = AnukulScope.of(context).hasSaved(r.id);
    return Scaffold(
      appBar: AppBar(
          title: Text(
              r.isReference ? 'Your movement reference' : 'Session analysis',
              style: context.text.titleMedium),
          actions: [
            IconButton(
                tooltip: 'Home',
                onPressed: () => _home(0),
                icon: const Icon(Icons.home_outlined))
          ]),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
                r.isReference
                    ? 'A starting point\nthat’s yours.'
                    : 'Your movement,\nin perspective.',
                style: context.text.headlineLarge),
            const SizedBox(height: 12),
            Text(
                'Wheelchair propulsion · ${r.profile.sideLabel} arm\n${r.dateLabel}',
                style: context.text.bodyMedium
                    ?.copyWith(color: AppColors.inkMuted)),
            const SizedBox(height: 24),
            AppCard(
                color: AppColors.forest,
                padding: const EdgeInsets.all(24),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Pill('OBSERVED ELBOW RANGE', dark: true),
                      const SizedBox(height: 24),
                      TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 800),
                          builder: (context, v, _) => Text(
                              '${(r.minElbow * v).round()}–${(r.maxElbow * v).round()}°',
                              style: context.text.displayLarge?.copyWith(
                                  fontSize: 49,
                                  color: AppColors.paper,
                                  letterSpacing: -2))),
                      const SizedBox(height: 12),
                      Text('2D estimate · central 90% of clear frames',
                          style: context.text.bodySmall
                              ?.copyWith(color: AppColors.sageSoft)),
                      const SizedBox(height: 24),
                      SizedBox(
                          height: 78,
                          width: double.infinity,
                          child: CustomPaint(painter: ElbowTracePainter(r))),
                      const SizedBox(height: 12),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('0 seconds',
                                style: context.text.bodySmall
                                    ?.copyWith(color: AppColors.sage)),
                            Text(
                                '${(r.pose.durationMs / 1000).toStringAsFixed(1)} seconds',
                                style: context.text.bodySmall
                                    ?.copyWith(color: AppColors.sage))
                          ]),
                    ])),
            const SizedBox(height: 12),
            AppCard(
                child: Column(children: [
              _MetricRow('Clear arm tracking', '${(r.coverage * 100).round()}%',
                  'Quality of the recording—not a movement score'),
              const Divider(height: 28),
              _MetricRow('Repeated elbow cycles', '${r.cycles}',
                  'A motion proxy; wheel contact is not detected'),
              const Divider(height: 28),
              _MetricRow(
                  'Cycle-time variation',
                  r.cycleVariation == null
                      ? 'Not enough data'
                      : '${r.cycleVariation!.toStringAsFixed(1)}%',
                  r.cycleVariation == null
                      ? 'Needs 4+ cycles and at least 85% clear tracking'
                      : 'Spread in cycle duration relative to its average'),
            ])),
            const SizedBox(height: 28),
            const SectionTitle('See what was measured'),
            const SizedBox(height: 12),
            AppCard(
                padding: const EdgeInsets.all(12),
                child: VideoReview(
                    key: ValueKey(r.videoPath),
                    path: r.videoPath,
                    pose: r.pose,
                    profile: r.profile)),
            const SizedBox(height: 10),
            Text(
                'Only reliable points on your selected arm are drawn. Tracking gaps remain gaps.',
                style: context.text.bodySmall),
            const SizedBox(height: 28),
            const SectionTitle('Your session notes'),
            const SizedBox(height: 12),
            NoteCard(
                title: r.isReference
                    ? 'Your reference, not your limit'
                    : 'Compared with your reference',
                body:
                    '${PropulsionAnalyzer.comparison(r)}${r.referenceMin != null ? '\nReference: ${r.referenceMin!.round()}–${r.referenceMax!.round()}°.' : ''}',
                icon: Icons.person_outline_rounded),
            const SizedBox(height: 12),
            NoteCard(
                title: 'Rhythm, without a grade',
                body: r.cycleVariation == null
                    ? 'We found repeated motion, but not enough clear cycles for a timing comparison. A longer, steady-camera clip can help.'
                    : 'Cycle duration varied by ${r.cycleVariation!.toStringAsFixed(1)}% relative to its average. Compare future sessions at the same pace and camera position; this is not a validated technique rating.',
                icon: Icons.waves_rounded),
            const SizedBox(height: 12),
            NoteCard(
                title: 'Respect your own movement',
                body:
                    '${r.profile.armMovement == ArmMovement.limited ? 'You selected limited arm movement. Keep using your comfortable range; do not chase a larger angle.' : 'Repeat familiar, comfortable strokes. A larger elbow range is not automatically an improvement.'} ${r.profile.trunkSupport ? 'Keep your usual trunk support. No trunk-rotation task is prescribed.' : 'No leg or trunk-rotation tasks are prescribed.'}',
                icon: Icons.accessible_forward_rounded),
            const SizedBox(height: 20),
            const NoteCard(
                title: 'What this cannot tell you',
                body:
                    'Not a medical assessment or a safe range-of-motion test. A single side view cannot establish bilateral symmetry, shoulder force, injury risk or sport eligibility. The general pose model is not yet validated for wheelchair athletes.'),
            if (!r.isReference) ...[
              const SizedBox(height: 20),
              AppButton(
                  label: 'Repeat the propulsion drill',
                  variant: AppButtonVariant.tonal,
                  onPressed: () =>
                      Navigator.push(context, appRoute(const DrillScreen())))
            ],
          ]),
      bottomNavigationBar: SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: AppButton(
            label: saved
                ? (r.isReference
                    ? 'Record training session'
                    : 'Saved · view progress')
                : (r.isReference ? 'Use as my reference' : 'Save session'),
            icon: saved ? Icons.check_rounded : Icons.bookmark_border_rounded,
            loading: _saving,
            onPressed: saved
                ? () {
                    if (r.isReference) {
                      Navigator.pushReplacement(
                          context,
                          appRoute(
                              const CaptureGuideScreen(isReference: false)));
                    } else {
                      _home(2);
                    }
                  }
                : _save,
          )),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow(this.label, this.value, this.detail);
  final String label, value, detail;
  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 20,
            runSpacing: 6,
            children: [
              Text(label, style: context.text.titleMedium),
              Text(value,
                  style: context.text.titleLarge
                      ?.copyWith(color: AppColors.forest))
            ]),
        const SizedBox(height: 6),
        Text(detail, style: context.text.bodySmall),
      ]);
}

class ElbowTracePainter extends CustomPainter {
  const ElbowTracePainter(this.result);
  final AnalysisResult result;
  @override
  void paint(Canvas canvas, Size size) {
    for (final y in [0.0, size.height / 2, size.height]) {
      canvas.drawLine(
          Offset(0, y),
          Offset(size.width, y),
          Paint()
            ..color = Colors.white12
            ..strokeWidth = 1);
    }
    final path = Path();
    bool connected = false;
    for (final frame in result.pose.frames) {
      final angle = PropulsionAnalyzer.elbowAngle(
          frame, result.profile, result.pose.width, result.pose.height);
      if (angle == null) {
        connected = false;
        continue;
      }
      final x = frame.ms / math.max(1, result.pose.durationMs) * size.width;
      final y = size.height * (1 - angle / 180);
      if (connected) {
        path.lineTo(x, y);
      } else {
        path.moveTo(x, y);
        connected = true;
      }
    }
    canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.mint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(covariant ElbowTracePainter old) => old.result != result;
}

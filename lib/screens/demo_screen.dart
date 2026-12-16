import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/demo_analysis.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import '../widgets/video_review.dart';
import 'camera_screen.dart';

class VideoSourceScreen extends StatefulWidget {
  const VideoSourceScreen({super.key});
  @override
  State<VideoSourceScreen> createState() => _VideoSourceScreenState();
}

class _VideoSourceScreenState extends State<VideoSourceScreen> {
  bool _busy = false;
  Future<void> _import() async {
    setState(() => _busy = true);
    try {
      final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (file != null && mounted) {
        await Navigator.push(
            context, appRoute(DemoInputScreen(path: file.path)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not open the video picker. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => JourneyPage(
        eyebrow: 'New analysis',
        title: 'Bring your\nmovement into focus.',
        subtitle: 'Import a training video or record a new one.',
        children: [
          const Pill('PREPARED DEMO'),
          const SizedBox(height: 24),
          AppCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Icon(Icons.video_library_outlined,
                    color: AppColors.forest, size: 34),
                const SizedBox(height: 16),
                Text('Already have a video?',
                    style: context.text.headlineMedium),
                const SizedBox(height: 8),
                Text(
                    'Select wheelchair_badminton.mp4 from Downloads, or choose any other clip.',
                    style: context.text.bodyMedium),
                const SizedBox(height: 20),
                AppButton(
                    label: 'Import a video',
                    icon: Icons.file_upload_outlined,
                    loading: _busy,
                    onPressed: _import)
              ])),
          const SizedBox(height: 16),
          AppCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Icon(Icons.videocam_outlined,
                    color: AppColors.forest, size: 34),
                const SizedBox(height: 16),
                Text('Capture a new session',
                    style: context.text.headlineMedium),
                const SizedBox(height: 8),
                Text('Open the camera and record a short movement.',
                    style: context.text.bodyMedium),
                const SizedBox(height: 20),
                AppButton(
                    label: 'Record a video',
                    variant: AppButtonVariant.tonal,
                    onPressed: _busy
                        ? null
                        : () => Navigator.push(
                            context,
                            appRoute(const CameraScreen(
                                isReference: false, demo: true))))
              ])),
          const SizedBox(height: 24),
          const NoteCard(
              title: 'A consistent demo experience',
              body:
                  'Every input opens the same prepared analysis of wheelchair_badminton.mp4. Measurements and landmark replay were generated from that sample—not from your selected video.'),
        ],
      );
}

class DemoInputScreen extends StatelessWidget {
  const DemoInputScreen({required this.path, super.key});
  final String path;
  @override
  Widget build(BuildContext context) => JourneyPage(
          eyebrow: 'Your selected clip',
          title: 'Video ready.',
          subtitle: 'Review your selection, then open the prepared demo.',
          bottom: AppButton(
              label: 'Show analysis',
              icon: Icons.auto_graph_rounded,
              onPressed: () => Navigator.pushReplacement(
                  context, appRoute(const DemoProcessingScreen()))),
          children: [
            AppCard(child: VideoReview(path: path)),
            const SizedBox(height: 20),
            const NoteCard(
                title: 'Demo output',
                body:
                    'The next screen always uses the bundled wheelchair badminton sample and its precomputed landmarks. Your selected clip is not analyzed or uploaded.'),
          ]);
}

class DemoProcessingScreen extends StatefulWidget {
  const DemoProcessingScreen({super.key});
  @override
  State<DemoProcessingScreen> createState() => _DemoProcessingScreenState();
}

class _DemoProcessingScreenState extends State<DemoProcessingScreen> {
  int _stage = 0;
  String? _error;
  static const stages = [
    'Loading the prepared sample',
    'Restoring MediaPipe landmark tracks',
    'Opening measurements and drills'
  ];
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await DemoAnalysis.load();
      for (var stage = 0; stage < stages.length; stage++) {
        if (!mounted) return;
        setState(() => _stage = stage);
        await Future<void>.delayed(const Duration(milliseconds: 650));
      }
      if (mounted) {
        Navigator.pushReplacement(
            context, appRoute(DemoResultsScreen(data: data)));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'The bundled demo could not be loaded. Reinstall the latest APK.');
      }
    }
  }

  @override
  Widget build(BuildContext context) => JourneyPage(
          eyebrow: 'Prepared demo',
          title: 'A closer look at\nthe movement.',
          subtitle:
              'Opening the sample analysis. No live inference is running.',
          children: [
            const SizedBox(height: 32),
            const Center(child: BrandMark(size: 90)),
            const SizedBox(height: 40),
            if (_error != null)
              NoteCard(title: 'Unable to load demo', body: _error!)
            else ...[
              for (var i = 0; i < stages.length; i++)
                Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(children: [
                      Icon(
                          i <= _stage
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          color: AppColors.forest),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Text(stages[i], style: context.text.bodyLarge))
                    ])),
              const SizedBox(height: 24),
              TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 400),
                  tween: Tween(end: (_stage + 1) / stages.length),
                  builder: (_, value, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child:
                          LinearProgressIndicator(value: value, minHeight: 6))),
            ],
          ]);
}

class DemoResultsScreen extends StatelessWidget {
  const DemoResultsScreen({required this.data, super.key});
  final DemoAnalysis data;
  @override
  Widget build(BuildContext context) => JourneyPage(
        eyebrow: 'Session analysis / Demo',
        title: 'Your game.\nA clearer perspective.',
        subtitle: 'Wheelchair Badminton · prepared sample',
        bottom: AppButton(
            label: 'Start guided drill',
            icon: Icons.play_arrow_rounded,
            onPressed: () =>
                Navigator.push(context, appRoute(const DemoDrillScreen()))),
        children: [
          AppCard(
              color: AppColors.forest,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Pill('MEDIAPIPE · PRECOMPUTED', dark: true),
                    const SizedBox(height: 20),
                    Text(
                        '${(data.pose.durationMs / 1000).toStringAsFixed(1)} seconds',
                        style: context.text.displayLarge
                            ?.copyWith(color: AppColors.paper)),
                    const SizedBox(height: 8),
                    Text(
                        '${data.metrics['detectedFrames']} / ${data.metrics['sampledFrames']} sampled frames with one pose detected',
                        style: context.text.bodyMedium
                            ?.copyWith(color: AppColors.sageSoft)),
                    const SizedBox(height: 16),
                    Text('Source: ${data.source}',
                        style: context.text.bodySmall
                            ?.copyWith(color: AppColors.mint))
                  ])),
          const SizedBox(height: 28),
          const SectionTitle('Movement tracking'),
          const SizedBox(height: 12),
          AppCard(
              padding: const EdgeInsets.all(12),
              child: VideoReview(
                  path: DemoAnalysis.videoAsset,
                  isAsset: true,
                  wholeBody: true,
                  pose: data.pose,
                  profile: const MovementProfile())),
          const SizedBox(height: 8),
          Text(
              'Play to see the source clip with synchronized body landmarks. Low-confidence points are hidden.',
              style: context.text.bodySmall),
          const SizedBox(height: 28),
          const SectionTitle('Measured from this clip'),
          const SizedBox(height: 12),
          for (final side in ['right', 'left'])
            Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(
                          '${side == 'right' ? 'Right' : 'Left'} elbow · observed range',
                          style: context.text.titleMedium),
                      const SizedBox(height: 12),
                      Text(data.elbowRange(side),
                          style: context.text.headlineLarge),
                      const SizedBox(height: 6),
                      Text(data.elbowCoverage(side),
                          style: context.text.bodySmall)
                    ]))),
          Text(
              '2D image-plane angles, 5th–95th percentile. Camera rotation and occlusion affect these estimates; this is not anatomical range or a target to exceed.',
              style: context.text.bodySmall),
          const SizedBox(height: 28),
          const SectionTitle('Technique notes'),
          const SizedBox(height: 12),
          const NoteCard(
              title: 'Focus on the return to ready',
              body:
                  'The sample shows racket-arm movement and chair repositioning. The guided demo rehearses returning to a comfortable ready position after a familiar stroke.',
              icon: Icons.sports_tennis_rounded),
          const SizedBox(height: 12),
          const NoteCard(
              title: 'Keep the next recording comparable',
              body:
                  'Use a steady phone and keep the arm and chair visible. This front/oblique clip does not support reliable push symmetry, force or injury-risk conclusions.',
              icon: Icons.videocam_outlined),
          const SizedBox(height: 20),
          const NoteCard(
              title: 'Prepared demonstration',
              body:
                  'Every imported or recorded video shows this same source clip and these same measurements. The drill is a scripted demonstration, not automatically prescribed coaching.'),
        ],
      );
}

class DemoDrillScreen extends StatefulWidget {
  const DemoDrillScreen({super.key});
  @override
  State<DemoDrillScreen> createState() => _DemoDrillScreenState();
}

class _DemoDrillScreenState extends State<DemoDrillScreen> {
  Timer? _timer;
  final _watch = Stopwatch();
  int _elapsed = 0;
  bool _started = false, _running = false;
  static const _duration = 60;
  void _toggle() {
    if (_running) {
      _watch.stop();
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_elapsed >= _duration) {
      _watch.reset();
      _elapsed = 0;
    }
    _watch.start();
    setState(() {
      _started = true;
      _running = true;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) return;
      setState(() => _elapsed = _watch.elapsed.inSeconds.clamp(0, _duration));
      if (_elapsed >= _duration) {
        _watch.stop();
        _timer?.cancel();
        setState(() => _running = false);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _watch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _elapsed >= _duration;
    final stage = _elapsed < 10
        ? 0
        : _elapsed < 30
            ? 1
            : _elapsed < 40
                ? 2
                : 3;
    const labels = [
      'Get comfortable',
      'Rehearse a familiar stroke',
      'Rest and reset',
      'Repeat your ready-position reset'
    ];
    return JourneyPage(
        eyebrow: 'Guided drill / Scripted demo',
        title: 'Ready-position\nreset.',
        subtitle: '60 seconds · seated · use your usual supports',
        bottom: AppButton(
            label: done
                ? 'Repeat drill'
                : _running
                    ? 'Pause drill'
                    : _started
                        ? 'Resume drill'
                        : 'Start drill',
            icon: _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
            onPressed: _toggle),
        children: [
          AppCard(
              color: AppColors.forest,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(done ? 'Drill complete' : labels[stage],
                        style: context.text.headlineMedium
                            ?.copyWith(color: AppColors.paper)),
                    const SizedBox(height: 20),
                    Text(done ? 'Well done.' : '${_duration - _elapsed}s',
                        style: context.text.displayLarge
                            ?.copyWith(color: AppColors.mint)),
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                        value: _elapsed / _duration,
                        color: AppColors.mint,
                        backgroundColor: Colors.white12)
                  ])),
          const SizedBox(height: 20),
          const StepRow('1', 'Settle in · 10 seconds',
              'Stay seated with your usual support. Use only movements you already perform comfortably.'),
          const StepRow('2', 'Stroke and return · 20 seconds',
              'Slowly rehearse a familiar racket movement, returning the hand to your comfortable ready position. No extra reach is required.'),
          const StepRow('3', 'Rest · 10 seconds',
              'Relax your arm and reset your position.'),
          const StepRow('4', 'Repeat · 20 seconds',
              'Repeat at your own pace. Skip any motion that does not suit you.'),
          const SizedBox(height: 16),
          const NoteCard(
              title: 'You control the pace',
              body:
                  'This is a scripted drill preview, not medical advice. Pause or stop if uncomfortable. Completion is timed, not verified by a camera.'),
        ]);
  }
}

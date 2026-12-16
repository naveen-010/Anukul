import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation.dart';
import '../models/analysis_result.dart';
import '../services/analysis_service.dart';
import '../services/propulsion_analyzer.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'camera_screen.dart';
import 'results_screen.dart';

class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen(
      {required this.path,
      required this.profile,
      required this.isReference,
      this.reference,
      this.service,
      super.key});
  final String path;
  final MovementProfile profile;
  final bool isReference;
  final AnalysisResult? reference;
  final AnalysisService? service;

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnalysisService _service =
      widget.service ?? MediaPipeAnalysisService();
  late final AnimationController _motion;
  StreamSubscription<double>? _subscription;
  double _progress = 0;
  int _stage = 0;
  String? _error;
  bool _leaving = false;

  static const _stages = <String>[
    'Opening on-device pose model',
    'Tracking your selected arm',
    'Checking usable measurements',
    'Comparing with your reference',
  ];

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _run();
  }

  Future<void> _run() async {
    try {
      if (widget.service != null || MediaPipeAnalysisService.supported) {
        _subscription = _service.progress.listen((progress) {
          if (mounted && !_leaving) {
            setState(() {
              _progress = progress * .94;
              _stage = 1;
            });
          }
        }, onError: (Object _) {
          /* The analysis Future carries actionable errors. */
        });
      }
      final video = await _service.analyze(widget.path);
      if (!mounted || _leaving) return;
      setState(() {
        _stage = 2;
        _progress = .96;
      });
      final result = PropulsionAnalyzer().measure(
          video: video,
          path: widget.path,
          profile: widget.profile,
          isReference: widget.isReference,
          reference: widget.reference);
      setState(() {
        _stage = 3;
        _progress = 1;
      });
      HapticFeedback.mediumImpact();
      _leaving = true;
      if (mounted) {
        Navigator.pushReplacement(
            context,
            appRoute(ResultsScreen(result: result, fromAnalysis: true),
                immersive: true));
      }
    } catch (e) {
      if (mounted && !_leaving) {
        setState(() => _error = e is AnalysisException
            ? e.message
            : 'This recording could not be analyzed. Try a different video.');
      }
    }
  }

  Future<void> _cancel() async {
    if (_leaving) return;
    _leaving = true;
    try {
      await _service.cancel();
    } finally {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    if (!_leaving) unawaited(_service.cancel());
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return JourneyPage(
          eyebrow: 'Recording check',
          title: 'Let’s get a\nclearer view.',
          subtitle: 'No result is better than a misleading one.',
          bottom: AppButton(
              label: 'Choose another recording',
              onPressed: () {
                _leaving = true;
                Navigator.pushReplacement(context,
                    appRoute(CameraScreen(isReference: widget.isReference)));
              }),
          children: [
            NoteCard(
                title: 'Why this clip needs another try',
                body: _error!,
                icon: Icons.videocam_off_outlined),
            const SizedBox(height: 24),
            const StepRow('1', 'Same side, all three joints',
                'Keep the selected shoulder, elbow and wrist visible, with one person in frame.'),
            const StepRow('2', 'Several comfortable strokes',
                'Use a 10–20 second clip. Keep the phone still and avoid forcing movement.'),
          ]);
    }
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion && _motion.isAnimating) _motion.stop();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: AppColors.forestDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _cancel();
        },
        child: Scaffold(
          backgroundColor: AppColors.forestDeep,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xl,
                AppSpace.xxl,
                AppSpace.xl,
                AppSpace.xl,
              ),
              child: ListView(
                children: [
                  Text(
                    'Analyzing your\nmovement',
                    style: context.text.displayLarge?.copyWith(
                      color: AppColors.paper,
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'MediaPipe is reading your video locally.\nYour recording never leaves this device.',
                    style: context.text.bodyLarge?.copyWith(
                      color: AppColors.sage,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: AnimatedBuilder(
                      animation: _motion,
                      builder: (context, _) => SizedBox.square(
                        dimension: 230,
                        child: CustomPaint(
                          painter: _AnalysisPainter(
                            phase: reduceMotion ? 0.5 : _motion.value,
                            progress: _progress,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _StageList(stages: _stages, activeIndex: _stage),
                  const SizedBox(height: AppSpace.xxl),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(end: _progress),
                            duration: const Duration(milliseconds: 420),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) =>
                                LinearProgressIndicator(
                              value: value,
                              minHeight: 6,
                              backgroundColor: Colors.white12,
                              color: AppColors.mint,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Text(
                        '${(_progress * 100).round()}%',
                        style: context.text.titleMedium?.copyWith(
                          color: AppColors.paper,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                      onPressed: _cancel,
                      child: const Text('Cancel analysis',
                          style: TextStyle(color: AppColors.mint))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StageList extends StatelessWidget {
  const _StageList({required this.stages, required this.activeIndex});

  final List<String> stages;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(stages.length, (index) {
        final complete = index < activeIndex;
        final active = index == activeIndex;
        return AnimatedOpacity(
          duration: const Duration(milliseconds: 260),
          opacity: active || complete ? 1 : 0.38,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: complete
                        ? AppColors.mint
                        : active
                            ? Colors.white.withValues(alpha: 0.14)
                            : Colors.transparent,
                    shape: BoxShape.circle,
                    border: complete ? null : Border.all(color: Colors.white24),
                  ),
                  child: complete
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: AppColors.forestDeep,
                        )
                      : active
                          ? const Padding(
                              padding: EdgeInsets.all(7),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.mint,
                              ),
                            )
                          : null,
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                    child: Text(
                  stages[index],
                  style: context.text.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                )),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _AnalysisPainter extends CustomPainter {
  const _AnalysisPainter({required this.phase, required this.progress});

  final double phase;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ringPaint = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(center, 56 + i * 25, ringPaint);
    }

    final sweepPaint = Paint()
      ..shader = SweepGradient(
        transform: GradientRotation(phase * math.pi * 2),
        colors: const [Colors.transparent, AppColors.mint, Colors.transparent],
        stops: const [0.42, 0.7, 1],
      ).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 104),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      sweepPaint,
    );

    final joints = <Offset>[
      Offset(size.width * 0.5, size.height * 0.26),
      Offset(size.width * 0.5, size.height * 0.4),
      Offset(size.width * 0.34, size.height * 0.47),
      Offset(size.width * 0.23, size.height * 0.62),
      Offset(size.width * 0.66, size.height * 0.47),
      Offset(size.width * 0.76, size.height * 0.61),
      Offset(size.width * 0.5, size.height * 0.66),
    ];
    final line = Paint()
      ..color = AppColors.sage.withValues(alpha: 0.82)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(joints[0], joints[1], line)
      ..drawLine(joints[1], joints[2], line)
      ..drawLine(joints[2], joints[3], line)
      ..drawLine(joints[1], joints[4], line)
      ..drawLine(joints[4], joints[5], line)
      ..drawLine(joints[1], joints[6], line);
    for (var i = 0; i < joints.length; i++) {
      final pulse = 3.5 + math.sin((phase * math.pi * 2) + i) * 1.4;
      canvas.drawCircle(
        joints[i],
        pulse,
        Paint()..color = i.isEven ? AppColors.mint : AppColors.amber,
      );
    }

    final scanY = size.height * (0.2 + phase * 0.62);
    final scanRect = Rect.fromLTWH(30, scanY - 18, size.width - 60, 36);
    canvas.drawRect(
      scanRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            AppColors.mint.withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ).createShader(scanRect),
    );
  }

  @override
  bool shouldRepaint(covariant _AnalysisPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.progress != progress;
}

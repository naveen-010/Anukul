import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'processing_screen.dart';

enum _CaptureState { idle, recording, ready }

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  _CaptureState _state = _CaptureState.idle;
  Timer? _timer;
  int _seconds = 0;
  bool _fromGallery = false;

  void _startRecording() {
    HapticFeedback.mediumImpact();
    setState(() {
      _state = _CaptureState.recording;
      _seconds = 0;
      _fromGallery = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _seconds++);
      if (_seconds >= 4) _stopRecording();
    });
  }

  void _stopRecording() {
    _timer?.cancel();
    if (_state != _CaptureState.recording) return;
    HapticFeedback.selectionClick();
    setState(() => _state = _CaptureState.ready);
  }

  void _importVideo() {
    HapticFeedback.selectionClick();
    setState(() {
      _state = _CaptureState.ready;
      _fromGallery = true;
      _seconds = 6;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.mint),
            SizedBox(width: 10),
            Text('Demo training video selected'),
          ],
        ),
      ),
    );
  }

  void _retake() {
    _timer?.cancel();
    setState(() {
      _state = _CaptureState.idle;
      _seconds = 0;
      _fromGallery = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isReady = _state == _CaptureState.ready;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF081B17),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF081B17),
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/images/wheelchair_athlete.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.2),
              color: _state == _CaptureState.recording
                  ? Colors.black.withValues(alpha: 0.08)
                  : null,
              colorBlendMode: BlendMode.darken,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, 0.25, 0.64, 1],
                  colors: [
                    Color(0xB8081B17),
                    Color(0x22081B17),
                    Color(0x15081B17),
                    Color(0xE6081B17),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.md,
                  AppSpace.sm,
                  AppSpace.md,
                  AppSpace.lg,
                ),
                child: Column(
                  children: [
                    _CameraTopBar(
                      state: _state,
                      seconds: _seconds,
                      onHelp: () => showFeatureSheet(
                        context,
                        title: 'Side-view framing',
                        description:
                            'Keep the full wheelchair and your upper body inside the guide. Leave a little room in front of the chair.',
                        icon: Icons.center_focus_strong_rounded,
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const CustomPaint(painter: _FrameGuidePainter()),
                          if (!isReady)
                            Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.md,
                                  vertical: AppSpace.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.42),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                                child: Text(
                                  'Keep your upper body and wheelchair inside the frame',
                                  textAlign: TextAlign.center,
                                  style: context.text.bodySmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          if (isReady)
                            Center(
                              child: Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.paper.withValues(alpha: 0.94),
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: AppColors.forest,
                                  size: 34,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: isReady
                          ? _ReadyControls(
                              key: const ValueKey('ready'),
                              fromGallery: _fromGallery,
                              seconds: _seconds,
                              onRetake: _retake,
                              onUse: () => Navigator.push(
                                context,
                                appRoute(
                                  const ProcessingScreen(),
                                  immersive: true,
                                ),
                              ),
                            )
                          : _RecordingControls(
                              key: const ValueKey('recording'),
                              isRecording: _state == _CaptureState.recording,
                              onRecord: _state == _CaptureState.recording
                                  ? _stopRecording
                                  : _startRecording,
                              onGallery: _importVideo,
                              onSwitch: () => showFeatureSheet(
                                context,
                                title: 'Camera switch',
                                description:
                                    'The mock camera uses one prepared view. Camera switching will be enabled with real capture.',
                                icon: Icons.cameraswitch_outlined,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraTopBar extends StatelessWidget {
  const _CameraTopBar({
    required this.state,
    required this.seconds,
    required this.onHelp,
  });

  final _CaptureState state;
  final int seconds;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const AppBackButton(dark: true),
        const Spacer(),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: state == _CaptureState.recording
                ? const Color(0xCC731F1B)
                : Colors.black.withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state == _CaptureState.recording) ...[
                const Icon(Icons.circle, color: Color(0xFFFF8F86), size: 11),
                const SizedBox(width: 8),
                Text(
                  '00:${seconds.toString().padLeft(2, '0')}',
                  style: context.text.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else
                Text(
                  'SIDE VIEW',
                  style: context.text.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    fontSize: 10,
                  ),
                ),
            ],
          ),
        ),
        const Spacer(),
        IconButton.filledTonal(
          onPressed: onHelp,
          icon: const Icon(Icons.help_outline_rounded),
          color: Colors.white,
          style: IconButton.styleFrom(
            backgroundColor: Colors.black38,
            minimumSize: const Size(48, 48),
          ),
        ),
      ],
    );
  }
}

class _RecordingControls extends StatelessWidget {
  const _RecordingControls({
    required this.isRecording,
    required this.onRecord,
    required this.onGallery,
    required this.onSwitch,
    super.key,
  });

  final bool isRecording;
  final VoidCallback onRecord;
  final VoidCallback onGallery;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _CameraAction(
          icon: Icons.video_library_outlined,
          label: 'Import',
          onTap: onGallery,
        ),
        Semantics(
          label: isRecording ? 'Stop recording' : 'Start recording',
          button: true,
          child: GestureDetector(
            onTap: onRecord,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              alignment: Alignment.center,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: isRecording ? 34 : 64,
                height: isRecording ? 34 : 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFE85D55),
                  shape: isRecording ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: isRecording ? BorderRadius.circular(9) : null,
                ),
              ),
            ),
          ),
        ),
        _CameraAction(
          icon: Icons.cameraswitch_outlined,
          label: 'Switch',
          onTap: onSwitch,
        ),
      ],
    );
  }
}

class _ReadyControls extends StatelessWidget {
  const _ReadyControls({
    required this.fromGallery,
    required this.seconds,
    required this.onRetake,
    required this.onUse,
    super.key,
  });

  final bool fromGallery;
  final int seconds;
  final VoidCallback onRetake;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: AppColors.success),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Text(
                  fromGallery
                      ? 'Training video ready'
                      : '${seconds.clamp(1, 99)} second capture ready',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Retake',
                  variant: AppButtonVariant.tonal,
                  onPressed: onRetake,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: AppButton(
                  label: 'Use Video',
                  onPressed: onUse,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CameraAction extends StatelessWidget {
  const _CameraAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          width: 66,
          height: 62,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 25),
              const SizedBox(height: 4),
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: Colors.white,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FrameGuidePainter extends CustomPainter {
  const _FrameGuidePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      12,
      size.height * 0.13,
      size.width - 24,
      size.height * 0.7,
    );
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const corner = 32.0;
    final path = Path()
      ..moveTo(rect.left, rect.top + corner)
      ..lineTo(rect.left, rect.top)
      ..lineTo(rect.left + corner, rect.top)
      ..moveTo(rect.right - corner, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.top + corner)
      ..moveTo(rect.right, rect.bottom - corner)
      ..lineTo(rect.right, rect.bottom)
      ..lineTo(rect.right - corner, rect.bottom)
      ..moveTo(rect.left + corner, rect.bottom)
      ..lineTo(rect.left, rect.bottom)
      ..lineTo(rect.left, rect.bottom - corner);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

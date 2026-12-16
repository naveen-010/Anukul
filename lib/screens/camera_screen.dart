import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../app_state.dart';
import '../navigation.dart';
import '../services/analysis_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import '../widgets/video_review.dart';
import 'processing_screen.dart';
import 'demo_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({required this.isReference, this.demo = false, super.key});
  final bool isReference;
  final bool demo;
  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  Timer? _timer;
  final _watch = Stopwatch();
  bool _recording = false, _busy = false, _picking = false;
  int _seconds = 0, _generation = 0;
  String? _path, _error;
  Future<void> _released = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _recover();
  }

  Future<void> _recover() async {
    if (!MediaPipeAnalysisService.supported) {
      setState(() => _error =
          'Recording and analysis are available in the Android app. Install the APK to continue.');
      return;
    }
    try {
      final lost = await ImagePicker().retrieveLostData();
      if (!mounted) return;
      if (lost.files?.isNotEmpty == true) {
        setState(() => _path = lost.files!.first.path);
        return;
      }
    } catch (_) {
      /* Fresh camera remains available if the picker had no recovery. */
    }
    await _initialize();
  }

  Future<void> _release() async {
    _generation++;
    _timer?.cancel();
    _watch.stop();
    final old = _camera;
    _camera = null;
    if (old != null) {
      _released = old.dispose();
      await _released;
    }
  }

  Future<void> _initialize() async {
    if (!MediaPipeAnalysisService.supported || !mounted) return;
    final generation = ++_generation;
    setState(() {
      _busy = true;
      _error = null;
    });
    CameraController? controller;
    try {
      await _released;
      if (!mounted || generation != _generation) return;
      final cameras = await availableCameras();
      if (!mounted || generation != _generation) return;
      if (cameras.isEmpty) {
        throw CameraException(
            'missing', 'No camera found. Import a video instead.');
      }
      final rear =
          cameras.where((c) => c.lensDirection == CameraLensDirection.back);
      controller = CameraController(
          rear.isNotEmpty ? rear.first : cameras.first, ResolutionPreset.high,
          enableAudio: false);
      await controller.initialize();
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
      if (!mounted || generation != _generation) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (_) {
      await controller?.dispose();
      if (mounted && generation == _generation) {
        setState(() => _error =
            'Camera unavailable. Allow camera access in Android Settings, then retry—or import a video.');
      }
    } finally {
      if (mounted && generation == _generation) setState(() => _busy = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_picking || _path != null) return;
    if (state == AppLifecycleState.inactive && _camera != null) {
      final interrupted = _recording;
      _release();
      setState(() {
        _recording = false;
        _busy = false;
        if (interrupted) _error = 'Recording interrupted. Please record again.';
      });
    } else if (state == AppLifecycleState.resumed &&
        _camera == null &&
        !_busy) {
      _initialize();
    }
  }

  Future<void> _record() async {
    if (_busy || _camera == null) return;
    setState(() => _busy = true);
    final generation = _generation;
    try {
      await _camera!.startVideoRecording();
      if (!mounted || generation != _generation) return;
      _watch
        ..reset()
        ..start();
      HapticFeedback.mediumImpact();
      setState(() {
        _recording = true;
        _seconds = 0;
      });
      _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
        if (!mounted) return;
        setState(() => _seconds = _watch.elapsed.inSeconds);
        if (_seconds >= 20 && !_busy) _stop();
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not start recording. Please retry.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _stop() async {
    if (_busy || !_recording || _camera == null) return;
    setState(() => _busy = true);
    _timer?.cancel();
    _watch.stop();
    try {
      final video = await _camera!.stopVideoRecording();
      await _release();
      if (mounted) setState(() => _path = video.path);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Recording could not be saved. Please retry.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _recording = false;
          _busy = false;
        });
      }
    }
  }

  Future<void> _import() async {
    if (_busy || _recording) return;
    setState(() {
      _picking = true;
      _busy = true;
    });
    await _release();
    try {
      final video = await ImagePicker().pickVideo(source: ImageSource.gallery);
      if (!mounted) return;
      if (video != null) {
        setState(() {
          _path = video.path;
          _error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not open this video. Try another file.');
      }
    } finally {
      _picking = false;
      if (mounted) {
        setState(() => _busy = false);
        if (_path == null) await _initialize();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = AnukulScope.of(context).profile;
    if (_path != null) {
      return JourneyPage(
          eyebrow: 'Review recording',
          title: 'Ready to look closer?',
          subtitle: widget.demo
              ? 'Review your recording, then open the prepared badminton demo.'
              : 'Check that your ${profile.sideLabel.toLowerCase()} arm stays in view. We analyze 5–25 second clips.',
          bottom: AppButton(
              label: widget.demo
                  ? 'Show analysis'
                  : widget.isReference
                      ? 'Analyze my reference'
                      : 'Analyze this session',
              icon: Icons.auto_graph_rounded,
              onPressed: () => Navigator.pushReplacement(
                  context,
                  appRoute(
                      widget.demo
                          ? const DemoProcessingScreen()
                          : ProcessingScreen(
                              path: _path!,
                              profile: profile,
                              isReference: widget.isReference,
                              reference: AnukulScope.of(context).reference),
                      immersive: true))),
          children: [
            AppCard(child: VideoReview(path: _path!, key: ValueKey(_path))),
            const SizedBox(height: 20),
            NoteCard(
                title:
                    widget.demo ? 'Prepared demo output' : 'On-device analysis',
                body: widget.demo
                    ? 'Every recording opens the bundled badminton sample and its precomputed MediaPipe landmarks. This recording is not analyzed or uploaded.'
                    : 'The next step uses the actual video frames. Low-confidence joints will be left out, never filled in.'),
            const SizedBox(height: 20),
            AppButton(
                label: 'Record again',
                variant: AppButtonVariant.tonal,
                onPressed: () async {
                  setState(() {
                    _path = null;
                    _error = null;
                  });
                  await _initialize();
                }),
          ]);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: PopScope(
            canPop: !_recording && !_busy,
            child: Scaffold(
              backgroundColor: AppColors.forestDeep,
              body: SafeArea(
                  child: Column(children: [
                Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 20, 12),
                    child: Row(children: [
                      IconButton(
                          tooltip: 'Back',
                          onPressed: _recording || _busy
                              ? null
                              : () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: AppColors.paper)),
                      const Spacer(),
                      Pill(
                          widget.demo
                              ? 'Recording · Demo'
                              : '${profile.sideLabel} side · ${widget.isReference ? 'Reference' : 'Training'}',
                          dark: true)
                    ])),
                Expanded(
                    child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(24),
                            child: ColoredBox(
                                color: Colors.black26,
                                child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (_camera?.value.isInitialized == true)
                                        Center(child: CameraPreview(_camera!))
                                      else
                                        Padding(
                                            padding: const EdgeInsets.all(24),
                                            child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  const Icon(
                                                      Icons.videocam_outlined,
                                                      size: 52,
                                                      color: AppColors.sage),
                                                  const SizedBox(height: 20),
                                                  Text(
                                                      _error ??
                                                          'Preparing your camera…',
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: context
                                                          .text.bodyLarge
                                                          ?.copyWith(
                                                              color: AppColors
                                                                  .paper)),
                                                  if (!_busy &&
                                                      MediaPipeAnalysisService
                                                          .supported)
                                                    TextButton(
                                                        onPressed: _initialize,
                                                        child: const Text(
                                                            'Retry camera',
                                                            style: TextStyle(
                                                                color: AppColors
                                                                    .mint)))
                                                ])),
                                      if (_camera?.value.isInitialized == true)
                                        Positioned(
                                            top: 16,
                                            left: 16,
                                            right: 16,
                                            child: Text(
                                                'Shoulder • elbow • wrist\nKeep all three in frame',
                                                textAlign: TextAlign.center,
                                                style: context.text.bodyMedium
                                                    ?.copyWith(
                                                        color: Colors.white,
                                                        shadows: [
                                                      const Shadow(
                                                          blurRadius: 10)
                                                    ]))),
                                      if (_recording)
                                        Positioned(
                                            bottom: 16,
                                            child: Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10),
                                                decoration: BoxDecoration(
                                                    color: AppColors.danger,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            99)),
                                                child: Text(
                                                    'REC  00:${_seconds.toString().padLeft(2, '0')} / 00:20',
                                                    style: const TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.w700)))),
                                    ]))))),
                Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(children: [
                      Text(
                          _recording
                              ? 'Repeat comfortable strokes. Stop at any time.'
                              : 'Record 10–20 seconds. Audio is off.',
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall
                              ?.copyWith(color: AppColors.sageSoft)),
                      const SizedBox(height: 18),
                      AppButton(
                          label:
                              _recording ? 'Stop recording' : 'Start recording',
                          icon: _recording
                              ? Icons.stop_rounded
                              : Icons.fiber_manual_record_rounded,
                          loading: _busy,
                          variant: AppButtonVariant.tonal,
                          onPressed: _camera == null
                              ? null
                              : _recording
                                  ? _stop
                                  : _record),
                      const SizedBox(height: 8),
                      TextButton.icon(
                          onPressed: _busy ||
                                  _recording ||
                                  !MediaPipeAnalysisService.supported
                              ? null
                              : _import,
                          icon: const Icon(Icons.video_library_outlined),
                          label: const Text('Import a video'),
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.mint)),
                    ])),
              ])),
            )));
  }
}

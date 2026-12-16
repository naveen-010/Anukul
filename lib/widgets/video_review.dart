import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../models/analysis_result.dart';
import '../theme/app_theme.dart';

class VideoReview extends StatefulWidget {
  const VideoReview(
      {required this.path,
      this.pose,
      this.profile,
      this.isAsset = false,
      this.wholeBody = false,
      super.key});
  final String path;
  final PoseVideo? pose;
  final MovementProfile? profile;
  final bool isAsset, wholeBody;
  @override
  State<VideoReview> createState() => _VideoReviewState();
}

class _VideoReviewState extends State<VideoReview> with WidgetsBindingObserver {
  late final VideoPlayerController _controller;
  String? _error;
  bool _overlay = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = widget.isAsset
        ? VideoPlayerController.asset(widget.path)
        : VideoPlayerController.file(File(widget.path));
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      await _controller.initialize();
      await _controller.setVolume(0);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'Video unavailable. Your saved measurements are still accessible.');
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _controller.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Padding(padding: const EdgeInsets.all(24), child: Text(_error!));
    }
    if (!_controller.value.isInitialized) {
      return const SizedBox(
          height: 220, child: Center(child: Text('Opening your recording…')));
    }
    return ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: _controller,
        builder: (context, value, _) {
          PoseFrame? frame;
          if (widget.pose != null) {
            final ms = value.position.inMilliseconds;
            for (final f in widget.pose!.frames) {
              if (f.ms > ms) break;
              frame = f;
            }
            if (frame != null && ms - frame.ms > 150) frame = null;
          }
          return Column(children: [
            ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 370),
                child: AspectRatio(
                    aspectRatio: value.aspectRatio,
                    child: Stack(fit: StackFit.expand, children: [
                      VideoPlayer(_controller),
                      if (_overlay && frame != null && widget.profile != null)
                        IgnorePointer(
                            child: CustomPaint(
                                painter: PoseOverlayPainter(
                                    frame, widget.profile!,
                                    wholeBody: widget.wholeBody))),
                    ]))),
            VideoProgressIndicator(_controller,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(vertical: 12),
                colors: const VideoProgressColors(
                    playedColor: AppColors.forest,
                    bufferedColor: AppColors.sage,
                    backgroundColor: AppColors.line)),
            Row(children: [
              IconButton(
                  tooltip:
                      value.isPlaying ? 'Pause recording' : 'Play recording',
                  onPressed: () async {
                    if (value.isPlaying) {
                      await _controller.pause();
                    } else {
                      if (value.position >= value.duration) {
                        await _controller.seekTo(Duration.zero);
                      }
                      await _controller.play();
                    }
                  },
                  icon: Icon(value.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded)),
              Text(
                  '${value.position.inSeconds}s / ${value.duration.inSeconds}s',
                  style: context.text.bodySmall),
              const Spacer(),
              if (widget.pose != null)
                TextButton.icon(
                    onPressed: () => setState(() => _overlay = !_overlay),
                    icon: Icon(
                        _overlay
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 18),
                    label: Text(_overlay ? 'Tracking on' : 'Tracking off')),
            ]),
          ]);
        });
  }
}

class PoseOverlayPainter extends CustomPainter {
  const PoseOverlayPainter(this.frame, this.profile, {this.wholeBody = false});
  final PoseFrame frame;
  final MovementProfile profile;
  final bool wholeBody;
  @override
  void paint(Canvas canvas, Size size) {
    if (frame.people != 1 || frame.points.length != 33) return;
    final indices =
        wholeBody ? List<int>.generate(33, (i) => i) : profile.landmarks;
    final points = indices.map((i) => frame.points[i]).toList();
    final line = Paint()
      ..color = AppColors.mint
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    Offset offset(PosePoint p) => Offset(p.x * size.width, p.y * size.height);
    final connections = wholeBody
        ? const [
            [0, 1],
            [1, 2],
            [2, 3],
            [3, 7],
            [0, 4],
            [4, 5],
            [5, 6],
            [6, 8],
            [9, 10],
            [11, 12],
            [11, 13],
            [13, 15],
            [15, 17],
            [15, 19],
            [15, 21],
            [17, 19],
            [12, 14],
            [14, 16],
            [16, 18],
            [16, 20],
            [16, 22],
            [18, 20],
            [11, 23],
            [12, 24],
            [23, 24],
            [23, 25],
            [25, 27],
            [27, 29],
            [29, 31],
            [27, 31],
            [24, 26],
            [26, 28],
            [28, 30],
            [30, 32],
            [28, 32]
          ]
        : const [
            [0, 1],
            [1, 2]
          ];
    for (final pair in connections) {
      if (points[pair[0]].reliable && points[pair[1]].reliable) {
        canvas.drawLine(offset(points[pair[0]]), offset(points[pair[1]]), line);
      }
    }
    for (final point in points.where((p) => p.reliable)) {
      canvas.drawCircle(
          offset(point), 6, Paint()..color = AppColors.forestDeep);
      canvas.drawCircle(offset(point), 4, Paint()..color = AppColors.mint);
    }
  }

  @override
  bool shouldRepaint(covariant PoseOverlayPainter old) =>
      frame != old.frame ||
      profile != old.profile ||
      wholeBody != old.wholeBody;
}

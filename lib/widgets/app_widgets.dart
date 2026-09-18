import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/analysis_result.dart';
import '../theme/app_theme.dart';

class PressableScale extends StatefulWidget {
  const PressableScale({
    required this.child,
    required this.onTap,
    this.semanticLabel,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool enabled;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.enabled ? (_) => _setPressed(true) : null,
        onTapUp: widget.enabled ? (_) => _setPressed(false) : null,
        onTapCancel: widget.enabled ? () => _setPressed(false) : null,
        onTap: widget.enabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _pressed ? 0.975 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: widget.enabled ? 1 : 0.48,
            duration: const Duration(milliseconds: 180),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final primary = variant == AppButtonVariant.primary;
    final background = primary ? AppColors.forest : AppColors.sageSoft;
    final foreground = primary ? AppColors.paper : AppColors.forestDeep;

    final button = PressableScale(
      onTap: loading ? null : onPressed,
      enabled: onPressed != null && !loading,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: primary
              ? const [
                  BoxShadow(
                    color: Color(0x21123B31),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.paper,
                ),
              )
            else if (icon != null)
              Icon(icon, size: 20, color: foreground),
            if (icon != null || loading) const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.fade,
                style: context.text.labelLarge?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

enum AppButtonVariant { primary, tonal }

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.color = AppColors.paper,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C123B31),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PressableScale(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: card,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.label, {this.action, this.onAction, super.key});

  final String label;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: context.text.bodySmall?.copyWith(
              color: AppColors.inkMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.25,
              fontSize: 11,
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child:
                Text(action!, style: const TextStyle(color: AppColors.forest)),
          ),
      ],
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({this.size = 44, this.onDark = false, super.key});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final background = onDark ? AppColors.paper : AppColors.forest;
    final foreground = onDark ? AppColors.forest : AppColors.paper;
    return Semantics(
      label: 'Anukul logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size * 0.34),
        ),
        child: CustomPaint(
          painter: _BrandPainter(foreground),
        ),
      ),
    );
  }
}

class _BrandPainter extends CustomPainter {
  const _BrandPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.09;
    final path = Path()
      ..moveTo(size.width * 0.26, size.height * 0.66)
      ..quadraticBezierTo(
        size.width * 0.43,
        size.height * 0.22,
        size.width * 0.56,
        size.height * 0.66,
      )
      ..quadraticBezierTo(
        size.width * 0.67,
        size.height * 0.86,
        size.width * 0.76,
        size.height * 0.42,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BrandPainter oldDelegate) =>
      oldDelegate.color != color;
}

class ScoreRing extends StatelessWidget {
  const ScoreRing({
    required this.score,
    this.size = 154,
    this.dark = false,
    this.animate = true,
    super.key,
  });

  final int score;
  final double size;
  final bool dark;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: score / 100),
      duration: animate && !reduceMotion
          ? const Duration(milliseconds: 1100)
          : Duration.zero,
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _ScoreRingPainter(progress: progress, dark: dark),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${(score * progress / (score / 100)).round()}',
                    style: context.text.displayLarge?.copyWith(
                      color: dark ? AppColors.paper : AppColors.forestDeep,
                      fontSize: size * 0.31,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'MOVEMENT SCORE',
                    style: context.text.bodySmall?.copyWith(
                      color: dark ? AppColors.sage : AppColors.inkMuted,
                      fontSize: 9,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({required this.progress, required this.dark});

  final double progress;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.shortestSide / 2 - 8;
    final track = Paint()
      ..color = dark ? Colors.white12 : AppColors.sageSoft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final value = Paint()
      ..color = dark ? AppColors.mint : AppColors.forest
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      value,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.dark != dark;
}

class ProgressChart extends StatelessWidget {
  const ProgressChart({required this.points, super.key});

  final List<ProgressPoint> points;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Movement score increased from 68 to 82 over four weeks',
      image: true,
      child: SizedBox(
        width: double.infinity,
        height: 190,
        child: CustomPaint(
          painter: _ProgressPainter(points),
        ),
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  const _ProgressPainter(this.points);

  final List<ProgressPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 16.0;
    const top = 18.0;
    const right = 16.0;
    const bottom = 34.0;
    final usableW = size.width - left - right;
    final usableH = size.height - top - bottom;
    final path = Path();
    final fill = Path();
    final offsets = <Offset>[];

    for (var i = 0; i < points.length; i++) {
      final x = left + usableW * i / (points.length - 1);
      final normalized = (points[i].score - 60) / 30;
      final y = top + usableH * (1 - normalized.clamp(0, 1));
      offsets.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final previous = offsets[i - 1];
        final midX = (previous.dx + x) / 2;
        path.cubicTo(midX, previous.dy, midX, y, x, y);
      }
    }

    fill
      ..addPath(path, Offset.zero)
      ..lineTo(offsets.last.dx, size.height - bottom)
      ..lineTo(offsets.first.dx, size.height - bottom)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4D8DB39A), Color(0x008DB39A)],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.forest
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );

    final dotPaint = Paint()..color = AppColors.forest;
    final haloPaint = Paint()..color = AppColors.paper;
    for (final point in offsets) {
      canvas.drawCircle(point, 6, haloPaint);
      canvas.drawCircle(point, 3.5, dotPaint);
    }

    final labelPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < points.length; i++) {
      labelPainter.text = TextSpan(
        text: points[i].label,
        style: const TextStyle(
          color: AppColors.inkMuted,
          fontSize: 11,
          fontFamily: 'AdwaitaSans',
        ),
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(
          offsets[i].dx - labelPainter.width / 2,
          size.height - labelPainter.height,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressPainter oldDelegate) =>
      oldDelegate.points != points;
}

class TrackingOverlay extends StatelessWidget {
  const TrackingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _TrackingPainter()));
  }
}

class _TrackingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(size.width * 0.52, size.height * 0.34),
      Offset(size.width * 0.42, size.height * 0.47),
      Offset(size.width * 0.33, size.height * 0.63),
      Offset(size.width * 0.55, size.height * 0.51),
      Offset(size.width * 0.50, size.height * 0.69),
    ];
    final linePaint = Paint()
      ..color = AppColors.mint.withValues(alpha: 0.9)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(points[0], points[1], linePaint)
      ..drawLine(points[1], points[2], linePaint)
      ..drawLine(points[0], points[3], linePaint)
      ..drawLine(points[3], points[4], linePaint);
    for (final point in points) {
      canvas.drawCircle(point, 6, Paint()..color = Colors.white);
      canvas.drawCircle(point, 3.5, Paint()..color = AppColors.forest);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> showFeatureSheet(
  BuildContext context, {
  required String title,
  required String description,
  IconData icon = Icons.auto_awesome_rounded,
  Widget? child,
}) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.sm,
        AppSpace.xl,
        AppSpace.xl + MediaQuery.viewPaddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.sageSoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: AppColors.forest),
          ),
          const SizedBox(height: AppSpace.md),
          Text(title, style: context.text.headlineMedium),
          const SizedBox(height: AppSpace.xs),
          Text(
            description,
            style: context.text.bodyLarge?.copyWith(color: AppColors.inkMuted),
          ),
          if (child != null) ...[
            const SizedBox(height: AppSpace.lg),
            child,
          ],
          const SizedBox(height: AppSpace.xl),
          AppButton(
            label: 'Got it',
            variant: AppButtonVariant.tonal,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({this.dark = false, super.key});

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Go back',
      button: true,
      child: IconButton.filledTonal(
        onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.arrow_back_rounded),
        color: dark ? Colors.white : AppColors.ink,
        style: IconButton.styleFrom(
          backgroundColor: dark ? Colors.black38 : AppColors.paper,
          minimumSize: const Size(48, 48),
        ),
      ),
    );
  }
}

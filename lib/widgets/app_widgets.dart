import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
      excludeSemantics: widget.semanticLabel != null,
      onTap: widget.enabled ? widget.onTap : null,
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
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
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
                textAlign: TextAlign.center,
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
    builder: (context) => SingleChildScrollView(
        child: Padding(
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
    )),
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

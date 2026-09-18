import 'dart:async';

import 'package:flutter/material.dart';

import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'app_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _timer = Timer(const Duration(milliseconds: 1550), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(appRoute(const AppShell()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animation = reduceMotion
        ? const AlwaysStoppedAnimation<double>(1)
        : CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            children: [
              const Spacer(),
              FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween(begin: 0.88, end: 1.0).animate(animation),
                  child: const BrandMark(size: 78),
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              FadeTransition(
                opacity: animation,
                child: Column(
                  children: [
                    Text(
                      'ANUKUL',
                      style: context.text.headlineLarge?.copyWith(
                        color: AppColors.forestDeep,
                        letterSpacing: 5,
                        fontSize: 29,
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      'Adaptive intelligence for every athlete.',
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              FadeTransition(
                opacity: animation,
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.sage,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.lg),
            ],
          ),
        ),
      ),
    );
  }
}

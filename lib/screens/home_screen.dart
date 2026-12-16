import 'package:flutter/material.dart';
import '../app_state.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'results_screen.dart';
import 'setup_screen.dart';
import 'demo_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({required this.onProgress, super.key});
  final VoidCallback onProgress;
  @override
  Widget build(BuildContext context) {
    final state = AnukulScope.of(context);
    final latest = state.sessions.isEmpty ? null : state.sessions.first;
    return SafeArea(
        bottom: false,
        child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
            children: [
              Row(children: [
                const BrandMark(size: 40),
                const SizedBox(width: 12),
                Text('ANUKUL',
                    style:
                        context.text.titleMedium?.copyWith(letterSpacing: 3)),
                const Spacer(),
                const Pill('DEMO')
              ]),
              const SizedBox(height: 28),
              Text(
                  state.calibrated
                      ? 'Ready for your\nnext session?'
                      : 'A better view of\nyour movement.',
                  style: context.text.headlineLarge),
              const SizedBox(height: 12),
              Text(
                  'Personal movement insights.\nBuilt around you, not a body type.',
                  style: context.text.bodyLarge
                      ?.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 24),
              AppCard(
                  color: AppColors.forest,
                  padding: EdgeInsets.zero,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(22)),
                            child: Stack(children: [
                              AspectRatio(
                                  aspectRatio: 1.65,
                                  child: Image.asset(
                                      'assets/images/wheelchair_court.png',
                                      fit: BoxFit.cover)),
                              Positioned(
                                  bottom: 8,
                                  right: 12,
                                  child: Text('Illustration',
                                      style: context.text.bodySmall?.copyWith(
                                          color: Colors.white,
                                          shadows: [
                                            const Shadow(blurRadius: 6)
                                          ]))),
                            ])),
                        Padding(
                            padding: const EdgeInsets.all(22),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('WHEELCHAIR BADMINTON',
                                      style: context.text.bodySmall?.copyWith(
                                          color: AppColors.mint,
                                          letterSpacing: 1.2,
                                          fontSize: 10)),
                                  const SizedBox(height: 10),
                                  Text('Find your rhythm.',
                                      style: context.text.headlineMedium
                                          ?.copyWith(color: AppColors.paper)),
                                  const SizedBox(height: 8),
                                  Text(
                                      'Import or record. Explore movement\ntracking and a guided drill.',
                                      style: context.text.bodyMedium?.copyWith(
                                          color: AppColors.sageSoft)),
                                  const SizedBox(height: 20),
                                  AppButton(
                                      label: 'Analyze a video',
                                      variant: AppButtonVariant.tonal,
                                      icon: Icons.arrow_forward_rounded,
                                      onPressed: () => Navigator.push(context,
                                          appRoute(const VideoSourceScreen()))),
                                ])),
                      ])),
              if (state.storageWarning != null) ...[
                const SizedBox(height: 20),
                NoteCard(
                    title: 'Saved data needs attention',
                    body: state.storageWarning!)
              ],
              const SizedBox(height: 28),
              SectionTitle(state.calibrated
                  ? 'Your foundation'
                  : 'Explore live analysis'),
              const SizedBox(height: 12),
              AppCard(
                  onTap: () => Navigator.push(
                      context,
                      appRoute(state.calibrated
                          ? ResultsScreen(result: state.reference!)
                          : const SetupScreen())),
                  child: Row(children: [
                    const Icon(Icons.person_outline_rounded,
                        color: AppColors.forest, size: 30),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                              state.calibrated
                                  ? 'Personal reference ready'
                                  : 'Experimental live analysis',
                              style: context.text.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                              state.calibrated
                                  ? '${state.profile.sideLabel} arm · ${state.reference!.rangeLabel} observed'
                                  : 'Separate from the prepared demo: set a personal reference for real on-device measurements.',
                              style: context.text.bodySmall),
                        ])),
                    const Icon(Icons.chevron_right_rounded),
                  ])),
              const SizedBox(height: 28),
              SectionTitle('Your training',
                  action: 'View progress', onAction: onProgress),
              const SizedBox(height: 12),
              if (latest != null)
                AppCard(
                    onTap: () => Navigator.push(
                        context, appRoute(ResultsScreen(result: latest))),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Latest propulsion session',
                              style: context.text.titleMedium),
                          const SizedBox(height: 12),
                          Text(latest.rangeLabel,
                              style: context.text.headlineLarge),
                          const SizedBox(height: 6),
                          Text(
                              '${latest.dateLabel} · ${latest.cycles} observed cycles',
                              style: context.text.bodySmall)
                        ]))
              else
                const NoteCard(
                    title: 'Your first session starts here',
                    body:
                        'Save a reference, then a training clip. Your history will show real measurements—no pre-filled scores.',
                    icon: Icons.show_chart_rounded),
              const SizedBox(height: 28),
              AppCard(
                  onTap: () => Navigator.push(
                      context, appRoute(const DemoDrillScreen())),
                  child: Row(children: [
                    const Icon(Icons.accessible_forward_rounded,
                        size: 32, color: AppColors.forest),
                    const SizedBox(width: 16),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('Ready-position reset',
                              style: context.text.titleMedium),
                          const SizedBox(height: 4),
                          Text('A guided, 60-second drill preview',
                              style: context.text.bodySmall)
                        ])),
                    const Icon(Icons.arrow_forward_rounded)
                  ])),
              const SizedBox(height: 20),
              Text(
                  'Research prototype · not a medical or injury-risk assessment',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall),
            ]));
  }
}

import 'package:flutter/material.dart';
import '../app_state.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'setup_screen.dart';
import 'athlete_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  Future<void> _clear(BuildContext context) async {
    final state = AnukulScope.of(context);
    final clear = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Delete local training data?',
                          style: context.text.headlineMedium),
                      const SizedBox(height: 12),
                      Text(
                          'This removes your athlete profile, reference, saved sessions and Anukul’s copies of your videos. Original gallery videos are not deleted. This cannot be undone.',
                          style: context.text.bodyLarge),
                      const SizedBox(height: 24),
                      AppButton(
                          label: 'Delete Anukul data',
                          onPressed: () => Navigator.pop(sheet, true)),
                      TextButton(
                          onPressed: () => Navigator.pop(sheet, false),
                          child: const Text('Keep my data')),
                    ]))));
    if (clear != true) return;
    try {
      await state.clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Anukul’s saved data was deleted. Original gallery videos were kept.')));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Could not delete all local data. Please try again.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AnukulScope.of(context);
    return SafeArea(
        bottom: false,
        child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
            children: [
              Text('Your profile', style: context.text.headlineLarge),
              const SizedBox(height: 12),
              Text('Your movement is personal.\nYour setup should be, too.',
                  style: context.text.bodyLarge
                      ?.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 28),
              AppCard(
                  color: AppColors.forest,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.accessible_forward_rounded,
                            size: 40, color: AppColors.mint),
                        const SizedBox(height: 20),
                        Text('Wheelchair Badminton',
                            style: context.text.headlineMedium
                                ?.copyWith(color: AppColors.paper)),
                        const SizedBox(height: 10),
                        Text(
                            '${state.profile.equipment}\n${state.profile.sideLabel} arm · ${state.calibrated ? 'Reference ready' : 'Reference not set'}',
                            style: context.text.bodyMedium
                                ?.copyWith(color: AppColors.sageSoft)),
                        const SizedBox(height: 20),
                        Pill('${state.sessions.length} saved training sessions',
                            dark: true)
                      ])),
              const SizedBox(height: 24),
              _ProfileRow(
                  'Athlete profile',
                  '${state.classification.impairments.length} impairment groups · ${state.classification.badmintonClass ?? 'Class not set'}',
                  Icons.person_outline_rounded,
                  () => Navigator.push(
                      context, appRoute(const AthleteProfileScreen()))),
              _ProfileRow(
                  'Movement preferences',
                  'Arm, equipment and support',
                  Icons.tune_rounded,
                  () => Navigator.push(context, appRoute(const SetupScreen()))),
              _ProfileRow(
                  'Record a new reference',
                  'Update your starting point',
                  Icons.center_focus_strong_rounded,
                  () => Navigator.push(context,
                      appRoute(const CaptureGuideScreen(isReference: true)))),
              _ProfileRow(
                  'Accessibility',
                  'Readable, captioned, touch-friendly',
                  Icons.accessibility_new_rounded,
                  () => showFeatureSheet(context,
                      title: 'Designed to be accessible',
                      description:
                          'Instructions are written, recordings do not require audio, and controls have screen-reader labels. Android text-size and reduced-motion settings are respected where possible. Spoken coaching is not included in this version.',
                      icon: Icons.accessibility_new_rounded)),
              _ProfileRow(
                  'Privacy & storage',
                  'Local processing. No account.',
                  Icons.shield_outlined,
                  () => showFeatureSheet(context,
                      title: 'Your video stays with you',
                      description:
                          'MediaPipe runs on this device. No videos, movement preferences or measurements are sent to a server. Saved sessions include a local video copy. Unsaved camera and imported clips may remain in app cache until Android clears it. Android cloud backup is disabled. Deleting local training data removes saved copies, not gallery originals.',
                      icon: Icons.shield_outlined)),
              _ProfileRow(
                  'About the analysis',
                  'Prepared demo + experimental live mode',
                  Icons.info_outline_rounded,
                  () => showFeatureSheet(context,
                      title: 'What Anukul measures',
                      description:
                          'The main demo always replays the bundled badminton clip with precomputed MediaPipe Full landmarks and scripted guidance, regardless of input. The separate experimental mode uses MediaPipe Lite on your video. Neither model is validated for wheelchair athletes. Saved impairment groups are context only; they do not adapt the demo or assign a sport class.',
                      icon: Icons.auto_graph_rounded)),
              _ProfileRow(
                  'Delete local training data',
                  'Remove saved references and videos',
                  Icons.delete_outline_rounded,
                  () => _clear(context)),
              const SizedBox(height: 24),
              Text(
                  'ANUKUL  /  RESEARCH PROTOTYPE 0.2\nOne sport. One drill. Your own reference.',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall),
            ]));
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow(this.title, this.subtitle, this.icon, this.onTap);
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
          onTap: onTap,
          child: Row(children: [
            Icon(icon, color: AppColors.forest),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: 5),
                  Text(subtitle, style: context.text.bodySmall)
                ])),
            const Icon(Icons.chevron_right_rounded)
          ])));
}

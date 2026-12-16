import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'camera_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  ArmSide _side = ArmSide.right;
  ArmMovement _movement = ArmMovement.comfortable;
  bool _support = false, _loaded = false, _saving = false;
  String _equipment = 'Manual wheelchair';
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loaded) {
      final p = AnukulScope.of(context).profile;
      _side = p.side;
      _movement = p.armMovement;
      _support = p.trunkSupport;
      _equipment = p.equipment;
      _loaded = true;
    }
  }

  Future<void> _continue() async {
    setState(() => _saving = true);
    final state = AnukulScope.of(context);
    try {
      await state.setProfile(MovementProfile(
          side: _side,
          armMovement: _movement,
          trunkSupport: _support,
          equipment: _equipment));
      if (!mounted) return;
      await Navigator.push(context,
          appRoute(CaptureGuideScreen(isReference: !state.calibrated)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Could not save preferences. Check available storage and try again.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => JourneyPage(
        eyebrow: '01 / Your setup',
        title: 'Your movement.\nYour starting point.',
        subtitle:
            'Tell us how you train. A diagnosis does not tell us how you move.',
        bottom: AppButton(
            label: 'Continue',
            onPressed: _movement == ArmMovement.notTrackable ? null : _continue,
            loading: _saving,
            icon: Icons.arrow_forward_rounded),
        children: [
          const NoteCard(
              title: 'Wheelchair Badminton',
              body:
                  'Supported drill: straight-line wheelchair propulsion. Racket technique and rallies are not analyzed.',
              icon: Icons.sports_tennis_rounded,
              dark: true),
          const SizedBox(height: 28),
          const SectionTitle('Your equipment'),
          const SizedBox(height: 12),
          for (final equipment in ['Manual wheelchair', 'Sports wheelchair'])
            ChoiceTile(
                title: equipment,
                subtitle: equipment == 'Manual wheelchair'
                    ? 'Handrim-propelled everyday chair'
                    : 'Handrim-propelled court chair',
                selected: _equipment == equipment,
                icon: Icons.accessible_forward_rounded,
                onTap: () => setState(() => _equipment = equipment)),
          const SizedBox(height: 20),
          const SectionTitle('Arm facing the camera'),
          const SizedBox(height: 12),
          for (final side in ArmSide.values)
            ChoiceTile(
                title: '${side == ArmSide.left ? 'Left' : 'Right'} arm',
                subtitle: 'Film from this side throughout both recordings',
                selected: _side == side,
                onTap: () => setState(() => _side = side)),
          const SizedBox(height: 20),
          const SectionTitle('What applies to this arm?'),
          const SizedBox(height: 12),
          ChoiceTile(
              title: 'Comfortable movement',
              subtitle: 'I can repeat my usual propulsion stroke',
              selected: _movement == ArmMovement.comfortable,
              onTap: () => setState(() => _movement = ArmMovement.comfortable)),
          ChoiceTile(
              title: 'Limited movement',
              subtitle: 'Keep instructions within my comfortable movement',
              selected: _movement == ArmMovement.limited,
              onTap: () => setState(() => _movement = ArmMovement.limited)),
          ChoiceTile(
              title: 'Different tracking needs',
              subtitle:
                  'Shoulder, elbow or wrist is absent, covered or replaced by a prosthesis',
              selected: _movement == ArmMovement.notTrackable,
              onTap: () =>
                  setState(() => _movement = ArmMovement.notTrackable)),
          if (_movement == ArmMovement.notTrackable)
            const Padding(
                padding: EdgeInsets.only(top: 8),
                child: NoteCard(
                    title: 'Not supported by this version',
                    body:
                        'This model cannot reliably interpret prosthetic or missing arm landmarks. Try the other side only if it suits your movement. We will not invent joints or advice.')),
          const SizedBox(height: 16),
          AppCard(
              child: Material(
                  color: Colors.transparent,
                  child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('I use trunk support'),
                      subtitle: const Text(
                          'Keep my usual support; no trunk-rotation tasks'),
                      value: _support,
                      onChanged: (v) => setState(() => _support = v)))),
          const SizedBox(height: 20),
          Text(
              'No leg movements are requested. Changing your setup requires a new reference. Sport eligibility is not assessed here.',
              style: context.text.bodySmall),
        ],
      );
}

class CaptureGuideScreen extends StatelessWidget {
  const CaptureGuideScreen({required this.isReference, super.key});
  final bool isReference;
  @override
  Widget build(BuildContext context) {
    final profile = AnukulScope.of(context).profile;
    return JourneyPage(
      eyebrow: isReference ? '02 / Personal reference' : '03 / Train',
      title: isReference
          ? 'Show us your\nnatural rhythm.'
          : 'Make this session\nyour own.',
      subtitle: isReference
          ? 'A short reference recording helps us compare you with you—not an ideal-body template.'
          : 'Repeat the same drill, camera position and comfortable pace for a meaningful comparison.',
      bottom: AppButton(
          label: 'Open camera',
          icon: Icons.videocam_outlined,
          onPressed: () => Navigator.push(
              context,
              appRoute(CameraScreen(isReference: isReference),
                  immersive: true))),
      children: [
        ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
                aspectRatio: 1.55,
                child: Image.asset('assets/images/wheelchair_court.png',
                    fit: BoxFit.cover))),
        const SizedBox(height: 8),
        Text('Illustration · use your usual chair and support',
            style: context.text.bodySmall),
        const SizedBox(height: 16),
        StepRow('1', '${profile.sideLabel} side, steady phone',
            'Keep one athlete, the wheelchair, and your shoulder, elbow and wrist visible. Use a clear, level space.'),
        StepRow(
            '2',
            profile.armMovement == ArmMovement.limited
                ? 'Use your usual limited range'
                : 'Repeat your comfortable stroke',
            'Record 10–20 seconds of familiar straight-line propulsion. No arm raises, forced extension or trunk rotation.'),
        const StepRow('3', 'Only what feels comfortable',
            'Stop if uncomfortable. This is movement observation, not a fitness test or a medical assessment.'),
        const SizedBox(height: 16),
        NoteCard(
            title: 'Private by design',
            body:
                'Video is processed on this Android device. No upload, account or coach is required. ${profile.trunkSupport ? 'Keep your normal trunk support in place.' : 'Keep your usual seated position.'}',
            icon: Icons.shield_outlined),
      ],
    );
  }
}

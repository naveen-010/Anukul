import 'package:flutter/material.dart';
import '../app_state.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'setup_screen.dart';

class DrillScreen extends StatelessWidget {
  const DrillScreen({super.key});
  @override
  Widget build(BuildContext context) => JourneyPage(
          eyebrow: 'Wheelchair Badminton / Foundation',
          title: 'Find a comfortable\npropulsion rhythm.',
          subtitle:
              'A familiar straight-line drill for observing your own movement. Not an assessment of badminton technique.',
          bottom: AppButton(
              label: 'Set up this drill',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => Navigator.push(
                  context,
                  appRoute(AnukulScope.of(context).calibrated
                      ? const CaptureGuideScreen(isReference: false)
                      : const SetupScreen()))),
          children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: AspectRatio(
                    aspectRatio: 1.4,
                    child: Image.asset('assets/images/wheelchair_court.png',
                        fit: BoxFit.cover))),
            const SizedBox(height: 8),
            Text('Illustration · 10–20 second recording',
                style: context.text.bodySmall),
            const SizedBox(height: 24),
            const StepRow('1', 'Prepare your space',
                'Use a clear, level area and your usual wheelchair setup. Position a stationary phone at the selected side.'),
            const StepRow('2', 'Use your normal stroke',
                'Repeat familiar pushes at a comfortable pace. Do not force extra reach or remove supports for the recording.'),
            const StepRow('3', 'Keep the next clip comparable',
                'Use the same side, camera position, chair and pace. Stop if uncomfortable.'),
            const SizedBox(height: 20),
            const NoteCard(
                title: 'What you will learn',
                body:
                    'Your observed elbow range, repeated elbow cycles and recording quality. These are starting measurements—not a prescription for more range, speed or force.'),
          ]);
}

import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/analysis_result.dart';
import '../navigation.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';
import 'results_screen.dart';
import 'setup_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});
  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool _all = false;
  @override
  Widget build(BuildContext context) {
    final state = AnukulScope.of(context);
    final sessions = state.sessions
        .where((s) =>
            s.profile.signature == state.profile.signature &&
            (_all || DateTime.now().difference(s.createdAt).inDays < 28))
        .toList();
    return SafeArea(
        bottom: false,
        child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 112),
            children: [
              Text('Your progress', style: context.text.headlineLarge),
              const SizedBox(height: 12),
              Text(
                  'A record of your movement.\nMeasured against your own starting point.',
                  style: context.text.bodyLarge
                      ?.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: 24),
              Wrap(spacing: 10, children: [
                for (final all in [false, true])
                  ChoiceChip(
                      label: Text(all ? 'All sessions' : 'Last 4 weeks'),
                      selected: _all == all,
                      onSelected: (_) => setState(() => _all = all),
                      selectedColor: AppColors.sageSoft,
                      side: BorderSide.none)
              ]),
              const SizedBox(height: 24),
              if (sessions.isEmpty) ...[
                const NoteCard(
                    title: 'Build your own baseline',
                    body:
                        'Saved training sessions will appear here. First record your personal reference, then repeat the drill. No sessions are simulated.',
                    icon: Icons.insights_outlined,
                    dark: true),
                const SizedBox(height: 24),
                AppButton(
                    label: state.calibrated
                        ? 'Record a training session'
                        : 'Create my reference',
                    onPressed: () => Navigator.push(
                        context,
                        appRoute(state.calibrated
                            ? const CaptureGuideScreen(isReference: false)
                            : const SetupScreen()))),
              ] else ...[
                AppCard(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const SectionTitle('Observed elbow range'),
                      const SizedBox(height: 16),
                      Text(sessions.first.rangeLabel,
                          style: context.text.headlineLarge),
                      const SizedBox(height: 8),
                      Text(
                          '${sessions.length} saved sessions · ${state.profile.sideLabel} arm',
                          style: context.text.bodySmall),
                      const SizedBox(height: 28),
                      SizedBox(
                          height: 180,
                          width: double.infinity,
                          child: CustomPaint(
                              painter: RangeHistoryPainter(sessions
                                  .take(8)
                                  .toList()
                                  .reversed
                                  .toList()))),
                      const SizedBox(height: 12),
                      Text(
                          'Oldest → newest · last ${sessions.length.clamp(1, 8)} sessions\nEach bar shows the observed low–high angle (0–180°).',
                          style: context.text.bodySmall),
                    ])),
                const SizedBox(height: 20),
                const NoteCard(
                    title: 'Change is not always improvement',
                    body:
                        'A wider angle is not a higher score. Compare recordings at similar pace and camera position. Only sessions with your current movement setup are shown.'),
                const SizedBox(height: 28),
                const SectionTitle('Session history'),
                const SizedBox(height: 12),
                for (final session in sessions)
                  Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                          onTap: () => Navigator.push(context,
                              appRoute(ResultsScreen(result: session))),
                          child: Row(children: [
                            const Icon(Icons.play_circle_outline_rounded,
                                color: AppColors.forest, size: 30),
                            const SizedBox(width: 14),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(session.dateLabel,
                                      style: context.text.titleMedium),
                                  const SizedBox(height: 5),
                                  Text(
                                      '${session.cycles} cycles · ${(session.coverage * 100).round()}% clear tracking',
                                      style: context.text.bodySmall)
                                ])),
                            Text(session.rangeLabel,
                                style: context.text.titleMedium),
                            const Icon(Icons.chevron_right_rounded)
                          ]))),
              ],
              if (state.reference != null) ...[
                const SizedBox(height: 24),
                AppButton(
                    label: 'View my personal reference',
                    variant: AppButtonVariant.tonal,
                    onPressed: () => Navigator.push(context,
                        appRoute(ResultsScreen(result: state.reference!))))
              ],
            ]));
  }
}

class RangeHistoryPainter extends CustomPainter {
  const RangeHistoryPainter(this.sessions);
  final List<AnalysisResult> sessions;
  @override
  void paint(Canvas canvas, Size size) {
    for (final angle in [0, 90, 180]) {
      final y = size.height * (1 - angle / 180);
      canvas.drawLine(
          Offset(30, y),
          Offset(size.width, y),
          Paint()
            ..color = AppColors.line
            ..strokeWidth = 1);
      final label = TextPainter(
          text: TextSpan(
              text: '$angle°',
              style: const TextStyle(fontSize: 10, color: AppColors.inkMuted)),
          textDirection: TextDirection.ltr)
        ..layout();
      label.paint(canvas, Offset(0, (y - 6).clamp(0, size.height - 12)));
    }
    for (var i = 0; i < sessions.length; i++) {
      final s = sessions[i];
      final x = 30 + (i + .5) / sessions.length * (size.width - 30);
      final top = Offset(x, size.height * (1 - s.maxElbow / 180));
      final bottom = Offset(x, size.height * (1 - s.minElbow / 180));
      canvas.drawLine(
          top,
          bottom,
          Paint()
            ..color = AppColors.sage
            ..strokeWidth = 12
            ..strokeCap = StrokeCap.round);
      for (final p in [top, bottom]) {
        canvas.drawCircle(p, 5, Paint()..color = AppColors.forest);
      }
    }
  }

  @override
  bool shouldRepaint(covariant RangeHistoryPainter old) =>
      sessions != old.sessions;
}

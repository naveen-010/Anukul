import 'dart:convert';
import 'dart:io';
import 'package:anukul/app_state.dart';
import 'package:anukul/data/demo_analysis.dart';
import 'package:anukul/models/athlete_classification.dart';
import 'package:anukul/screens/athlete_profile_screen.dart';
import 'package:anukul/screens/demo_screen.dart';
import 'package:anukul/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('prepared fixture has real, ordered timestamps and confidence gates',
      () async {
    final data = await DemoAnalysis.load();
    expect(data.source, 'wheelchair_badminton.mp4');
    expect(data.pose.durationMs, 8950);
    expect(data.pose.frames.length, 116);
    expect(data.elbowRange('right'), '67–169°');
    expect(data.elbowRange('left'), 'Limited visibility');
    var previous = -1;
    for (final frame in data.pose.frames) {
      expect(frame.ms, greaterThan(previous));
      expect(frame.ms, lessThan(data.pose.durationMs));
      expect(frame.points.length, anyOf(0, 33));
      previous = frame.ms;
    }
  });

  test('profile persists, restores multiple selections and clears locally',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('anukul-profile-test-');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (_) async => directory.path);
    addTearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      await directory.delete(recursive: true);
    });
    final state = AnukulState();
    await state.load();
    await state.setClassification(const AthleteClassification(
        impairments: ['muscle_power', 'coordination'], badmintonClass: 'WH2'));
    final restored = AnukulState();
    await restored.load();
    expect(
        restored.classification.impairments, ['muscle_power', 'coordination']);
    expect(restored.classification.badmintonClass, 'WH2');
    // Updating movement preferences must not erase the athlete information.
    await restored.setProfile(restored.profile);
    final json = jsonDecode(
            await File('${directory.path}/anukul/state.json').readAsString())
        as Map;
    expect((json['classification'] as Map)['badmintonClass'], 'WH2');
    await restored.clear();
    expect(restored.classification.impairments, isEmpty);
    final cleared = AnukulState();
    await cleared.load();
    expect(cleared.classification.badmintonClass, isNull);
  });

  test('old or unknown classification metadata remains optional', () {
    expect(AthleteClassification.fromJson({}).impairments, isEmpty);
    final value = AthleteClassification.fromJson({
      'impairments': ['vision', 'unknown', 'vision'],
      'badmintonClass': 'invalid',
    });
    expect(value.impairments, ['vision']);
    expect(value.badmintonClass, isNull);
  });

  testWidgets('impairment selections allow multiple choices and save',
      (tester) async {
    final state = AnukulState();
    await tester.pumpWidget(AnukulScope(
        state: state,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Builder(
              builder: (context) => Scaffold(
                  body: TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                              builder: (_) => const AthleteProfileScreen())),
                      child: const Text('Edit')))),
        )));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Impaired muscle power'));
    await tester.tap(find.text('Impaired passive range of movement'));
    await tester.tap(find.text('Save athlete profile'));
    await tester.pumpAndSettle();
    expect(state.classification.impairments, ['muscle_power', 'passive_range']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guided drill starts, pauses and resumes', (tester) async {
    await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const DemoDrillScreen()));
    await tester.tap(find.text('Start drill'));
    await tester.pump();
    expect(find.text('Pause drill'), findsOneWidget);
    await tester.tap(find.text('Pause drill'));
    await tester.pump();
    expect(find.text('Resume drill'), findsOneWidget);
    await tester.tap(find.text('Resume drill'));
    await tester.pump();
    expect(find.text('Pause drill'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'video choices and athlete profile fit a small phone with large text',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final page in [
      const VideoSourceScreen(),
      const AthleteProfileScreen()
    ]) {
      await tester.pumpWidget(AnukulScope(
          state: AnukulState(),
          child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!),
            home: page,
          )));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -2400));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}

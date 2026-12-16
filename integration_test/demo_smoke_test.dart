import 'dart:io';
import 'package:anukul/screens/demo_screen.dart';
import 'package:anukul/theme/app_theme.dart';
import 'package:anukul/widgets/video_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
      'prepared analysis replays bundled video with landmarks and opens drill',
      (tester) async {
    await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const DemoProcessingScreen()));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    for (var i = 0;
        i < 20 && find.byType(DemoResultsScreen).evaluate().isEmpty;
        i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.byType(DemoResultsScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(VideoReview), 250);
    await tester.pumpAndSettle();
    for (var i = 0;
        i < 20 && find.byTooltip('Play recording').evaluate().isEmpty;
        i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(find.byTooltip('Play recording'), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Play recording'));
    await tester.tap(find.byTooltip('Play recording'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.byTooltip('Pause recording'), findsOneWidget);
    expect(
        find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter is PoseOverlayPainter),
        findsOneWidget);
    await tester.tap(find.byTooltip('Pause recording'));
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();
    final root = await getApplicationDocumentsDirectory();
    await File('${root.path}/demo-qa.png')
        .writeAsBytes(await binding.takeScreenshot('demo-results'));
    await tester.tap(find.text('Start guided drill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start drill'));
    await tester.pump();
    expect(find.text('Pause drill'), findsOneWidget);
    await tester.tap(find.text('Pause drill'));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}

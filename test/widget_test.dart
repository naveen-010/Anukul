import 'package:anukul/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:anukul/app_state.dart';
import 'package:anukul/screens/app_shell.dart';
import 'package:anukul/screens/setup_screen.dart';
import 'package:anukul/theme/app_theme.dart';
import 'package:anukul/widgets/app_widgets.dart';

void main() {
  testWidgets('launches with Anukul branding', (tester) async {
    await tester.pumpWidget(const AnukulApp());
    expect(find.text('ANUKUL'), findsOneWidget);
    expect(
      find.text('Adaptive intelligence for every athlete.'),
      findsOneWidget,
    );
  });

  testWidgets('home has real empty states and all navigation works',
      (tester) async {
    await tester.pumpWidget(AnukulScope(
        state: AnukulState(),
        child: MaterialApp(theme: AppTheme.light, home: const AppShell())));
    expect(find.text('A better view of\nyour movement.'), findsOneWidget);
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Build your own baseline'), findsOneWidget);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
    await tester.tap(find.text('Analyze'));
    await tester.pumpAndSettle();
    expect(find.text('Bring your\nmovement into focus.'), findsOneWidget);
    expect(find.text('Import a video'), findsOneWidget);
    expect(find.text('Record a video'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unsupported arm choice disables continue, including large text',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AnukulScope(
        state: AnukulState(),
        child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(1.4)),
                child: child!),
            home: const SetupScreen())));
    await tester.scrollUntilVisible(find.text('Different tracking needs'), 400,
        scrollable: find.byType(Scrollable).first);
    await Scrollable.ensureVisible(
        tester.element(find.text('Different tracking needs')),
        alignment: .4);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Different tracking needs'));
    await tester.pumpAndSettle();
    final button = tester.widget<AppButton>(find.byType(AppButton));
    expect(button.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}

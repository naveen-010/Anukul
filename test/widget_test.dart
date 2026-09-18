import 'package:anukul/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('launches with Anukul branding', (tester) async {
    await tester.pumpWidget(const AnukulApp());
    expect(find.text('ANUKUL'), findsOneWidget);
    expect(
      find.text('Adaptive intelligence for every athlete.'),
      findsOneWidget,
    );
  });
}

import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ExampleApp renders splash controls', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.text('Custom Native Splash Example'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.tap(find.text('Set Progress 50%'));
    await tester.pump();
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Hide Native Splash'));
    await tester.pump();
    expect(find.text('Sent hideSplash to native channel.'), findsOneWidget);
  });
}

import 'package:example/main.dart';
import 'package:example/screens/basic_2_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ExampleApp renders basic flavor splash controls',
      (tester) async {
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

  testWidgets('ExampleApp renders basic_2 flavor empty screen', (tester) async {
    await tester.pumpWidget(const ExampleApp(flavor: 'basic_2'));
    expect(find.byType(Basic2SplashPage), findsOneWidget);
    expect(find.text('Custom Native Splash Example'), findsNothing);
  });
}

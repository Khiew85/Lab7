import 'package:flutter_test/flutter_test.dart';
import 'package:lab7/main.dart';

void main() {
  testWidgets('ServiceVault home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const ServiceVaultApp());
    await tester.pumpAndSettle();

    expect(find.text('ServiceVault'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
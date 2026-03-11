import 'package:flutter_test/flutter_test.dart';
import 'package:authorization_system/main.dart';

void main() {
  testWidgets('App should render without crashing', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AuthorizationApp());
    await tester.pumpAndSettle();
  });
}

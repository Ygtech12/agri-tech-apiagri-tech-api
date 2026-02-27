import 'package:flutter_test/flutter_test.dart';
import 'package:agri_tech_ethiopia/main.dart';

void main() {
  testWidgets('App launch smoke test', (WidgetTester tester) async {
    // አፑ መነሳት መቻሉን ብቻ ቼክ ያደርጋል
    await tester.pumpWidget(const MyApp(isLoggedIn: false));
    expect(find.byType(MyApp), findsOneWidget);
  });
}
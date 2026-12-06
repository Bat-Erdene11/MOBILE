import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scoreboard/main.dart';

void main() {
  testWidgets('scoreboard loads and switches sports', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('🏀 Сагсан бөмбөг'), findsOneWidget);
    expect(find.text('Гэрийн баг'), findsOneWidget);

    await tester.tap(find.text('Гар бөмбөг'));
    await tester.pumpAndSettle();

    expect(find.text('🏐 Гар бөмбөг'), findsOneWidget);
    expect(find.text('А баг'), findsOneWidget);
  });
}

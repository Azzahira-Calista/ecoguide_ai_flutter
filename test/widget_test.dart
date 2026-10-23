import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoguide_ai/main.dart';

void main() {
  testWidgets('EcoGuideApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: EcoGuideApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(EcoGuideApp), findsOneWidget);
  });
}

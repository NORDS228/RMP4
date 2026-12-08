import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rmp4/main.dart';

void main() {
  testWidgets('does not offer key entry and shows Bible search', (
    tester,
  ) async {
    await tester.pumpWidget(const BibleApp(hasApiKey: false));

    expect(find.text('СЛОВО РЯДОМ'), findsOneWidget);
    expect(find.text('По ситуации'), findsOneWidget);
    expect(find.text('По ссылке'), findsOneWidget);
    expect(find.text('API Ninjas key'), findsNothing);
    expect(find.text('Сменить ключ'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pump();

    expect(
      find.text(
        'API-ключ не настроен. Проверь файл lib/local_api_key.dart.',
      ),
      findsOneWidget,
    );
  });
}

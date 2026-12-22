import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fly/main.dart';

void main() {
  testWidgets('FutureBuilder показывает строку через 3 секунды', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    expect(find.text('Данные загружены!'), findsOneWidget);
  });

  testWidgets('pushNamed открывает второй экран', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    await tester.tap(find.text('Открыть второй экран'));
    await tester.pumpAndSettle();
    expect(find.text('Привет с главного экрана!'), findsOneWidget);
  });
}

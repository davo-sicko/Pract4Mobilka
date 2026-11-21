import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cities_world/core/locator.dart';
import 'package:cities_world/main.dart';

/// Проверяет переключение основных разделов без настоящих сетевых запросов.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await getIt.reset();
    await setupLocator();
  });
  testWidgets('Навигация по избранному и сравнению', (tester) async {
    await tester.pumpWidget(const CitiesApp());
    expect(find.text('Откройте новый город'), findsOneWidget);
    await tester.tap(find.text('Избранное'));
    await tester.pumpAndSettle();
    expect(find.text('Ваши сохранённые места'), findsOneWidget);
    await tester.tap(find.text('Сравнение'));
    await tester.pumpAndSettle();
    expect(find.text('Два города — один взгляд'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}


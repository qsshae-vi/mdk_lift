import 'dart:io';

import 'package:allure_flutter_test/integration_test.dart';
import 'package:flutter/material.dart';

import '../test/helpers/fixture.dart';
import 'screens/monitoring_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized(); // binding для разрешения выполнения тестов на эмулятре

  installAllure(
    lifecycle: AllureLifecycle(
      config: AllureConfig(
        resultsDirectory:
            '${Directory.systemTemp.path}/allure-results', // Запись отчётов на сам эмулятор, в CI - выгрузим
      ),
    ),
  );

  late Fixture fixture;

  setUp(() async {
    fixture = Fixture();
    await fixture.wire.reset();
  });

  tearDown(() async {
    await fixture.close();
  });

  testWidgets('Test_UI_1. Отображение экрана мониторинга', (
    WidgetTester tester,
  ) async {
    try {
      // arrange + act
      final screen = await step('Открыть экран мониторинга', (_) async {
        return await fixture.openMonitoring(tester);
      });

      // assert
      await step('Проверить наличие заголовка экрана', (_) {
        expect(screen.title, findsOneWidget);
      });
    } finally {
      // Освобождение дерева виджетов
      await tester.pumpWidget(const SizedBox.shrink()); // "размонтируем" экран
    }
  });

  testWidgets('Test_UI_2. Проверка отображения справочника событий', (
    tester,
  ) async {
    // фrrange
    final screen = MonitoringScreen(tester);
    const categories = ['Отключение', 'Авария', 'Неисправность', 'Информация'];

    try {
      await step('Открыть экран мониторинга', (_) async {
        await tester.pumpWidget(fixture.createMonitoringScreen());
      });

      await step('Проверить начальное состояние экрана', (_) {
        expect(screen.title, findsOneWidget);
        expect(
          screen.directory.title,
          findsNothing,
        ); // пока нет заголовка справочника
      });

      // Act
      await step('Открыть справочник событий', (_) async {
        await screen.openHelper();
      });

      // Assert
      await step('Проверить открытие справочника', (_) {
        expect(screen.directory.title, findsOneWidget);
      });

      await step('Проверить наличие категорий событий', (_) {
        for (final category in categories) {
          expect(screen.directory.category(category), findsOneWidget);
        }
      });

      // act
      await step('Закрыть справочник событий', (_) async {
        await screen.directory.close();
      });

      // assert
      await step('Проверить возврат к экрану мониторинга', (_) {
        expect(screen.directory.title, findsNothing);
        expect(screen.title, findsOneWidget);
      });
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });
}

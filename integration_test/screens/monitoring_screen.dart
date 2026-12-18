import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../components/event_directory_component.dart';

class MonitoringScreen {
  final WidgetTester tester;
  MonitoringScreen(this.tester);

  // Заголовок экрана
  Finder get title => find.text('Режим мониторинга');

  Finder get connectionError => find.text('Нет соединения с сервером');

  // кнопка открытия справочника
  Finder get helpButton => find.byIcon(Icons.help_outline);

  EventDirectoryComponent get directory => EventDirectoryComponent(tester);

  // Открытие справочника
  Future<void> openHelper() async {
    await tester.tap(helpButton);
    await tester.pumpAndSettle();
  }
}

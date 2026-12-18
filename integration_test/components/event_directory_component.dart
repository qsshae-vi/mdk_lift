import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Page Component справочника событий
class EventDirectoryComponent {
  final WidgetTester tester;
  EventDirectoryComponent(this.tester);

  Finder get title => find.text('Справочник событий');  // get превращает метод в вычисляемое свойство

  // корневой элемент компонента
  Finder get root => find.ancestor(
    of: title,
    matching: find.byType(Drawer),
  );

  // поиск категории внутри справочника
  Finder category(String name) => find.descendant(
    of: root,
    matching: find.text(name),
  );

  // закрытие по свайпу
  Future<void> close() async {
    await tester.drag(root, const Offset(400, 0));
    await tester.pumpAndSettle();
  }
}
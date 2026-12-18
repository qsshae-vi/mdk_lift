import 'package:allure_flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;

import 'package:mdklift/data/remote/dto/okean_event_dto.dart';

import '../helpers/fixture.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  late Fixture fixture;

  setUp(() async {
    fixture = Fixture();

    await step('Подготовить тестовое окружение', (_) async {
      await fixture.wire.reset();
    });
  });

  tearDown(() async {
    await step('Очистить тестовое окружение', (_) async {
      await fixture.close();
    });
  });

  test(
    'Test_INT_1. Корректность сопоставления событий с характеристиками из локального справочника',
    () async {
      // arrange
      const elevatorId = 1;
      const expectedEvents = {
        225: (
          eventId: 'E1',
          name: 'О1 Авария по фазам ГП',
          iconName: 'O1',
          priority: 4,
          category: 'Отключение',
        ),
        241: (
          eventId: 'F1',
          name: 'Н7 Авария привода дверей',
          iconName: 'H7',
          priority: 3,
          category: 'Неисправность',
        ),
        227: (
          eventId: 'E3',
          name: 'О3 Аварийная блокировка',
          iconName: 'O3',
          priority: 4,
          category: 'Отключение',
        ),
      };

      // act
      final response = await step(
        'Получить текущие события лифта $elevatorId',
        (_) => fixture.api.events(block: elevatorId),
      );

      final events = await step(
        'Преобразовать ответ в DTO',
        (_) => response.map(OkeanEventDto.fromJson).toList(),
      );

      // assert
      await step('Проверить состав кодов событий', (_) {
        expect(
          events.map((event) => event.code),
          unorderedEquals(
            expectedEvents.keys,
          ), // сравниваем содержмое без учёта порядка
        );
      });

      for (final dto in events) {
        await step('Проверить характеристики события ${dto.code}', (_) async {
          final actual = await fixture.mapper.map(dto);
          final expected = expectedEvents[dto.code];

          if (expected == null) {
            fail('Нет заданных значений для собвтия с кодом ${dto.code}');
          }

          expect(
            actual.eventId,
            expected.eventId,
            reason: 'Некорректный идентификатор события',
          );

          expect(
            actual.name,
            expected.name,
            reason: 'Некорректное название события',
          );

          expect(
            actual.iconName,
            expected.iconName,
            reason: 'Некорректная иконка события',
          );

          expect(
            actual.priority,
            expected.priority,
            reason: 'Некорректный приоритет события',
          );

          expect(
            actual.category,
            expected.category,
            reason: 'Некорректная категория события',
          );
        });
      }
    },
  );
}

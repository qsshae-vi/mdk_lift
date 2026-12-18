import 'package:dio/dio.dart';
import 'package:mdklift/data/remote/dio_okean_api_client.dart';
import 'package:mdklift/data/remote/dto/okean_event_dto.dart';
import 'package:allure_flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;

import '../helpers/wire.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized(); // иначе ошибка на этапе инициализации Allure

  late Wire wire;
  late DioOkeanApiClient api;

  // Подготовка перед каждым тестом
  setUp(() async {
    wire = Wire();
    await step('Подготовить тестовое окружение', (_) async {
      await wire.reset();
    });
    api = client();
  });

  tearDown(() async {
    await step('Очистить тестовое окружение', (_) async {
      await wire.close();
    });
  });

  test('Test_API_1. Получение лифтов заданной группы', () async {
    // arrange
    const parentId = 111;

    // act
    final blocks = await step('Запросить лифты группы $parentId', (_) {
      return api.blocks(parent: parentId);
    });

    // assert
    await step('Проверить, что получено только 2 лифта', (_) {
      expect(blocks.length, 2);
    });

    await step('Проверить, что получены только лифты 1 и 6', (_) {
      expect(blocks.map((block) => block['id']), unorderedEquals([1, 6]));
    });

    await step('Проверить принадлежность обоих лифтов группе $parentId', (_) {
      expect(
        blocks.map((block) => block['parent']),
        everyElement(parentId.toString()),
      );
    });
  });

  test('Test_API_2. Получение текущих активных событий лифта', () async {
    // arrange
    const blockId = 1;

    // act
    final response = await step('Запросить текущие события лифта $blockId', (
      _,
    ) {
      return api.events(block: blockId);
    });

    final events = await step('Преобразовать JSON в OkeanEventDto', (_) {
      return response.map(OkeanEventDto.fromJson).toList();
    });

    // assert
    await step('Проверить, что получены 3 события', (_) {
      expect(events.length, 3);
    });

    // проверка, что парсинг прошёл без ошибок
    await step('Проверить коды событий 225, 241 и 227', (_) {
      expect(
        events.map((event) => event.code),
        unorderedEquals([225, 241, 227]),
      );
    });

    await step('Убедиться, что все три события активны', (_) {
      expect(events.every((event) => event.isActive), isTrue);
    });

    await step('Проверить время начала события 225', (_) {
      final event = events.singleWhere((event) => event.code == 225);
      expect(event.start, DateTime(2026, 12, 15, 10, 1));
    });
  });

  test(
    'Test_API_3. Обработка ошибки авторизации при неверном пароле',
    () async {
      // arrange
      final invalidApi = client(password: 'wrong');

      // act & assert
      await step(
        'Запросить корневую группу с неверным паролем и проверить HTTP 401',
        (_) async {
          await expectLater(
            invalidApi.rootGroup(),
            throwsA(
              isA<DioException>().having(
                (error) => error.response?.statusCode,
                'HTTP status code',
                401,
              ),
            ),
          );
        },
      );
    },
  );
}

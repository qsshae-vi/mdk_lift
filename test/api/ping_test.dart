import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:allure_flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:mdklift/data/remote/dio_okean_api_client.dart';

import '../helpers/wire.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  late Wire wire;
  late DioOkeanApiClient api;

  setUp(() async {
    wire = Wire();
    await step('Подготовить тестовое окружение WireMock', (_) async {
      await wire.reset();
    });
    api = client();
  });

  tearDown(() async {
    await step('Очистить тестовое окружение WireMock', (_) async {
      await wire.close();
    });
  });

  test('Test_API_4. Проверка доступности после двух ответов 503', () async {
    await step('Проверить исходный ответ 200', (_) async {
      expect(await api.ping(), 200);
    });

    await step('Перевести сценарий server в Unavailable', (_) async {
      await wire.state('server', 'Unavailable');
    });

    await step('Убедиться, что два запроса подряд дают 503', (_) async {
      for (var i = 0; i < 2; i++) {
        await expectLater(
          api.ping(),
          throwsA(
            isA<DioException>().having(
              (error) => error.response?.statusCode,
              'HTTP',
              503,
            ),
          ),
        );
      }
    });

    await step('Восстановить server и проверить ответ 200', (_) async {
      await wire.state('server', 'Started');
      expect(await api.ping(), 200);
    });
  });
}

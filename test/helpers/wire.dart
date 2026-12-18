import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mdklift/data/remote/dio_okean_api_client.dart';

final host = Platform.isAndroid ? '10.0.2.2' : '127.0.0.1';
const port = 8089;

const prefix = '/api/okean4-server/v1';

DioOkeanApiClient client({String password = 'test'}) {
  return DioOkeanApiClient(
    host: host,
    port: port,
    login: 'test',
    password: password,
  );
}

class Wire {
  /*  1. Создание экземпляра тестируемого HTTP-клиента с параметрами тестового окружения
  2. Предоставление программного интерфейса для управления WireMock через его Admin API */

  final dio = Dio(BaseOptions(baseUrl: 'http://$host:$port/__admin'));

  // Сброс тестового окружения
  Future<void> reset() async {
    await dio.post('/scenarios/reset');
  }

  // конкретное состояние сценария
  Future<void> state(String scenario, String value) async {
    await dio.put('/scenarios/$scenario/state', data: {'state': value});
  }

  Future<void> close() async {
    try {
      await reset();
    } finally {
      dio.close();
    }
  }
}

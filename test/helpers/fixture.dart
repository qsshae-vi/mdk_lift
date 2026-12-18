import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mdklift/core/utils/notification_service.dart';
import 'package:mdklift/data/database/app_database.dart';
import 'package:mdklift/data/implementations/elevator_active_events_repository_impl.dart';
import 'package:mdklift/data/implementations/elevator_history_repository_impl.dart';
import 'package:mdklift/data/implementations/elevator_repository.dart';
import 'package:mdklift/data/mock/mock_auth_repository_impl.dart';
import 'package:mdklift/data/remote/okean_event_mapper.dart';
import 'package:mdklift/data/remote/okean_events_sync_service.dart';
import 'package:mdklift/domain/elevator_events_sync_service.dart';
import 'package:mdklift/presentation/screens/elevators_monitoring_screen.dart';

import '../../integration_test/screens/monitoring_screen.dart';
import 'wire.dart';

// Паттерн для подготавления окружения
class Fixture {
  final wire = Wire();

  final db = AppDatabase.forTesting();

  late final activeRepository = ElevatorActiveEventsRepositoryImpl(
    db.activeEventsDao,
  );
  late final historyRepository = ElevatorHistoryRepositoryImpl(
    db.historyEventsDao,
  );

  // сопоставление событий с локальным справочником
  late final mapper = OkeanEventMapper(db.eventTypesDao);

  // Сервис сохранения событий в БД
  late final syncService = ElevatorEventsSyncService(
    activeRepository: activeRepository,
    historyRepository: historyRepository,
    notificationService: NotificationService(),
  );

  final api = client();

  // Сервис синхронизации с сервером
  late final service = OkeanEventsSyncService(
    api: api,
    elevatorsDao: db.elevatorsDao,
    eventMapper: mapper,
    syncService: syncService,
  );

  // один цикл синхронизации
  Future<void> sync() async {
    await service.syncAll();
    expect(service.isServerAvailable.value, isTrue);
  }

  Future<void> close() async {
    service.dispose();

    try {
      await db.close();
    } finally {
      await wire.close();
    }
  }

  Widget createMonitoringScreen() {
    return MaterialApp(
      home: ElevatorsMonitoring(
        authRepository: MockAuthRepositoryImpl(),
        onLogOut: () {},
        repository: ElevatorRepositoryImpl(db.elevatorsDao, db.activeEventsDao),
        activeRepository: activeRepository,
        historyRepository: historyRepository,
        elevatorsDao: db.elevatorsDao,
        eventTypesDao: db.eventTypesDao,
        okeanEventsSyncService: service,
      ),
    );
  }

  // Открытие экрана мониторинга
  Future<MonitoringScreen> openMonitoring(WidgetTester tester) async {
    await sync();
    await tester.pumpWidget(createMonitoringScreen());
    await tester.pumpAndSettle();
    return MonitoringScreen(tester);
  }
}

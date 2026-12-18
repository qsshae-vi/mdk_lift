import 'package:drift/drift.dart';
import 'package:mdklift/data/database/app_database.dart';
import 'package:mdklift/data/database/dao/active_events_dao.dart';
import 'package:mdklift/data/database/elevators_table.dart';
import 'package:mdklift/data/database/objects_table.dart';
import 'package:mdklift/data/database/service_info_table.dart';
import 'package:mdklift/domain/entities/elevator.dart';
import 'package:mdklift/domain/entities/elevator_event.dart';
import 'package:mdklift/domain/entities/elevator_service_info.dart';

part 'elevators_dao.g.dart';

@DriftAccessor(tables: [ElevatorsTable, ObjectsTable, ServiceInfoTable])
class ElevatorsDao extends DatabaseAccessor<AppDatabase>
    with _$ElevatorsDaoMixin {
  late final ActiveEventsDao activeEventsDao;

  ElevatorsDao(super.db) {
    activeEventsDao = ActiveEventsDao(db);
  }

  Future<List<Elevator>> getElevators() async {
    final query = select(elevatorsTable).join([
      innerJoin(
        objectsTable,
        objectsTable.objectId.equalsExp(elevatorsTable.objectId),
      ),
      innerJoin(
        serviceInfoTable,
        serviceInfoTable.elevatorId.equalsExp(elevatorsTable.elevatorId),
      ),
      //..where(elevatorsTable.isVisible.equals(true))
    ]);

    final rows = await query.get();

    final elevators = <Elevator>[];

    for (final row in rows) {
      final elevator = row.readTable(elevatorsTable);
      final serviceInfo = row.readTable(serviceInfoTable);
      final object = row.readTable(objectsTable);

      final activeEventsDb = await activeEventsDao.getActiveEventsByElevatorId(
        elevator.elevatorId,
      );

      final activeEvents = activeEventsDb.map((event) {
        return ElevatorEvent(
          eventId: event.eventId,
          iconName: event.iconName,
          name: event.eventName,
          priority: event.priority,
          category: event.category,
        );
      }).toList();

      elevators.add(
        Elevator(
          elevatorId: elevator.elevatorId,
          inventoryNumber: elevator.serialNumber,
          type: elevator.purposeType,
          model: elevator.model,
          serviceInfo: ElevatorServiceInfo(
            capacityKg: serviceInfo.carryingCapacityKg,
            maxPeople: serviceInfo.maxPeople,
            address:
                '${object.city}, ул. ${object.street}, д. ${object.houseNumber}'
                '${object.entrance != null ? ', подъезд ${object.entrance}' : ''}',
            commissioningDate: serviceInfo.commissioningDate,
            lastInspectionDate: serviceInfo.lastMaintenanceDate,
            nextInspectionDate: serviceInfo.nextMaintenanceDate,
          ),
          activeEvents: activeEvents,
        ),
      );
    }

    return elevators;
  }

  Future<Elevator?> getElevatorById(int elevatorId) async {
    final elevators = await getElevators();

    try {
      return elevators.firstWhere((e) => e.elevatorId == elevatorId);
    } catch (_) {
      return null;
    }
  }
}

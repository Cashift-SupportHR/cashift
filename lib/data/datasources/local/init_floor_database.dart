import 'dart:async';

import 'package:froom/froom.dart';
import 'package:injectable/injectable.dart';
import 'package:sqflite/sqflite.dart' as sqflite;

import '../../../domain/entities/attendance/attendance_offline_query.dart';
import '../../../presentation/presentationUser/geofence/data/models/geofence_exit_report.dart';
import 'attendance_offline_query_dao.dart';
import 'geofence_exit_report_dao.dart';

part 'init_floor_database.g.dart'; // the generated code will be there

@Database(version: 2, entities: [AttendanceOfflineQuery, GeofenceExitReport])
abstract class InitFloorDatabase extends FroomDatabase {
  AttendanceOfflineQueryDao get attendanceQueryOfflineDao;

  GeofenceExitReportDao get geofenceExitReportDao;

  /// v2: adds the geofence exit reports queue.
  static final migration1to2 = Migration(1, 2, (database) async {
    await database.execute(
        'CREATE TABLE IF NOT EXISTS `GeofenceExitReport` (`clientEventId` TEXT NOT NULL, `workKind` TEXT, `workSessionId` INTEGER, `occurredAtUtc` TEXT, `latitude` REAL, `longitude` REAL, `accuracyMeters` REAL, `isMockLocation` INTEGER, `boundaryVersion` INTEGER, PRIMARY KEY (`clientEventId`))');
  });

  static init () async {
    final database = await $FroomInitFloorDatabase
        .databaseBuilder('offline_database.db')
        .addMigrations([migration1to2])
        .build();
    return database;
  }
}

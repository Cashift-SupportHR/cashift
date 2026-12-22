import 'package:froom/froom.dart';

import '../../../presentation/presentationUser/geofence/data/models/geofence_exit_report.dart';

@dao
abstract class GeofenceExitReportDao {
  @Query('SELECT * FROM GeofenceExitReport')
  Future<List<GeofenceExitReport>> fetchAllGeofenceExitReports();

  @Insert(onConflict: OnConflictStrategy.replace)
  Future<void> insertGeofenceExitReport(GeofenceExitReport report);

  @delete
  Future<void> deleteGeofenceExitReports(List<GeofenceExitReport> reports);
}

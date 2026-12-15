import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../data/datasources/local/constants.dart';
import '../../../../../data/datasources/local/init_floor_database.dart';
import '../data_sources/geofence_provider.dart';
import '../models/geofence_exit_report.dart';
import '../models/work_boundary_dto.dart';

@Injectable()
class GeofenceRepository {
  /// The server accepts an exit report only within 48 hours of the exit.
  static const reportMaxAge = Duration(hours: 48);

  /// The server accepts up to 50 reports per request.
  static const reportsBatchSize = 50;

  final GeofenceAPI _api;
  final SharedPreferences preferences;

  GeofenceRepository(this._api, this.preferences);

  /// Remote

  Future<WorkBoundaryDto?> fetchMyWorkBoundary() async {
    final response = await _api.fetchMyWorkBoundary();
    return response.payload;
  }

  /// Saved boundary of the open shift

  Future<void> saveBoundary(WorkBoundaryDto boundary) async {
    await preferences.setString(
        LocalConstants.GeofenceWorkBoundary, jsonEncode(boundary.toJson()));
  }

  WorkBoundaryDto? getSavedBoundary() {
    final json = preferences.getString(LocalConstants.GeofenceWorkBoundary);
    if (json == null || json.isEmpty) return null;
    try {
      return WorkBoundaryDto.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  Future<void> clearBoundary() async {
    await preferences.remove(LocalConstants.GeofenceWorkBoundary);
  }

  /// "Exit already reported, waiting for the device to come back inside"

  bool isOutside() =>
      preferences.getBool(LocalConstants.GeofenceIsOutside) ?? false;

  Future<void> setOutside(bool value) async {
    await preferences.setBool(LocalConstants.GeofenceIsOutside, value);
  }

  /// Disclosure shown to the employee before the first monitoring

  bool isDisclosureShown() =>
      preferences.getBool(LocalConstants.GeofenceDisclosureShown) ?? false;

  Future<void> setDisclosureShown() async {
    await preferences.setBool(LocalConstants.GeofenceDisclosureShown, true);
  }

  /// Exit reports queue

  Future<void> saveExitReport(GeofenceExitReport report) async {
    InitFloorDatabase database = await InitFloorDatabase.init();
    await database.geofenceExitReportDao.insertGeofenceExitReport(report);
  }

  static bool _sending = false;

  /// Sends the saved reports with their original `clientEventId`.
  /// A report is deleted once the server answers (recorded, duplicate or
  /// rejected are all final). On failure (e.g. no internet) it stays saved
  /// and is sent again later.
  Future<void> sendPendingExitReports() async {
    if (_sending) return;
    _sending = true;
    try {
      InitFloorDatabase database = await InitFloorDatabase.init();
      final dao = database.geofenceExitReportDao;
      final reports = await dao.fetchAllGeofenceExitReports();
      if (reports.isEmpty) return;

      final expired = reports.where(_isExpired).toList();
      if (expired.isNotEmpty) {
        await dao.deleteGeofenceExitReports(expired);
      }

      final pending = reports.where((e) => !_isExpired(e)).toList();
      for (var i = 0; i < pending.length; i += reportsBatchSize) {
        final end = (i + reportsBatchSize < pending.length)
            ? i + reportsBatchSize
            : pending.length;
        final batch = pending.sublist(i, end);
        await _api.reportGeofenceExits(batch);
        await dao.deleteGeofenceExitReports(batch);
      }
    } catch (e) {
      print('sendPendingExitReports $e');
    } finally {
      _sending = false;
    }
  }

  bool _isExpired(GeofenceExitReport report) {
    final occurredAt = DateTime.tryParse(report.occurredAtUtc ?? '');
    if (occurredAt == null) return true;
    return DateTime.now().toUtc().difference(occurredAt) > reportMaxAge;
  }
}

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:injectable/injectable.dart';
import 'package:shiftapp/extensions/extensions.dart';
import 'package:uuid/uuid.dart';

import '../../../data/datasources/remote/api_exception.dart';
import 'locationservice.dart';
import '../geofence/data/models/geofence_exit_report.dart';
import '../geofence/data/models/work_boundary_dto.dart';
import '../geofence/data/repositories/geofence_repository.dart';
import 'geofence_geometry.dart';

/// Watches the project boundary during the open shift (from a successful
/// check-in until check-out) and saves + sends one exit report each time
/// the device leaves the boundary by more than `exitToleranceMeters`.
@LazySingleton()
class GeofenceMonitor {
  final GeofenceRepository _repository;

  GeofenceMonitor(this._repository);

  StreamSubscription<Position>? _subscription;
  WorkBoundaryDto? _boundary;

  bool get isMonitoring => _subscription != null;

  bool isDisclosureShown() => _repository.isDisclosureShown();

  Future<void> setDisclosureShown() => _repository.setDisclosureShown();

  /// Resends the saved exit reports (e.g. when the internet is back).
  Future<void> sendPendingExitReports() =>
      _repository.sendPendingExitReports();

  /// Called with `workBoundary` of the check-in / check-out response, and
  /// with the result of `MyWorkBoundary` on app open.
  Future<void> applyBoundary(WorkBoundaryDto? boundary) async {
    if (boundary == null || !boundary.isMonitored()) {
      await stop();
      return;
    }
    try {
      final saved = _repository.getSavedBoundary();
      if (saved?.workSessionId != boundary.workSessionId ||
          saved?.workKind != boundary.workKind) {
        await _repository.setOutside(false);
      }
      await _repository.saveBoundary(boundary);
      _boundary = boundary;
      _startListening();
      await _checkCurrentPosition();
    } catch (e) {
      print('GeofenceMonitor applyBoundary $e');
    }
  }

  /// Called on app open: refreshes the boundary of the open shift from the
  /// server, or resumes from the saved one when the server can't be reached.
  Future<void> syncBoundary() async {
    try {
      final boundary = await _repository.fetchMyWorkBoundary();
      await applyBoundary(boundary);
    } catch (e) {
      if (_isNoOpenShift(e)) {
        await stop();
      } else {
        final saved = _repository.getSavedBoundary();
        if (saved != null) {
          await applyBoundary(saved);
        }
      }
    }
  }

  /// Stops monitoring and removes the saved boundary. Saved reports that
  /// were not sent yet stay on the device until they are sent.
  Future<void> stop() async {
    try {
      await _subscription?.cancel();
      _subscription = null;
      _boundary = null;
      await _repository.clearBoundary();
      await _repository.setOutside(false);
      _repository.sendPendingExitReports();
    } catch (e) {
      print('GeofenceMonitor stop $e');
    }
  }

  void _startListening() {
    if (_subscription != null) return;
    final strings = Get.context?.getStrings();
    _subscription = LocationService.startWorkMonitoringStream(
      notificationTitle: strings?.geofence_notification_title ?? '',
      notificationText: strings?.geofence_notification_text ?? '',
    ).listen(
      _onPosition,
      onError: (e) {
        // e.g. no location permission or GPS off: release the stream so the
        // next sync (app open / internet back) starts it again.
        print('GeofenceMonitor stream $e');
        _releaseStream();
      },
      onDone: _releaseStream,
      cancelOnError: true,
    );
  }

  void _releaseStream() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// First check right after check-in, without waiting for the first move.
  Future<void> _checkCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      await _onPosition(position);
    } catch (e) {
      print('GeofenceMonitor current position $e');
    }
  }

  Future<void> _onPosition(Position position) async {
    final boundary = _boundary;
    if (boundary == null || !boundary.isMonitored()) return;

    final tolerance = boundary.getExitTolerance();
    // Weak GPS readings (e.g. inside buildings) would give false exits.
    if (position.accuracy > tolerance) return;

    final points = boundary.points!;
    final lat = position.latitude, lng = position.longitude;

    if (GeofenceGeometry.isInside(lat, lng, points)) {
      if (_repository.isOutside()) {
        await _repository.setOutside(false);
      }
      return;
    }

    if (_reportingExit || _repository.isOutside()) return;

    final distance = GeofenceGeometry.distanceToPolygonMeters(lat, lng, points);
    if (distance <= tolerance) return;

    _reportingExit = true;
    try {
      final report = GeofenceExitReport(
        clientEventId: const Uuid().v4(),
        workKind: boundary.workKind,
        workSessionId: boundary.workSessionId,
        occurredAtUtc: position.timestamp.toUtc().toIso8601String(),
        latitude: lat,
        longitude: lng,
        accuracyMeters: position.accuracy,
        isMockLocation: position.isMocked,
        boundaryVersion: boundary.boundaryVersion,
      );
      // Saved before sending, so it is resent with the same id on failure.
      await _repository.saveExitReport(report);
      await _repository.setOutside(true);
      _repository.sendPendingExitReports();
    } catch (e) {
      print('GeofenceMonitor report exit $e');
    } finally {
      _reportingExit = false;
    }
  }

  /// Guards against two readings arriving together creating two reports.
  bool _reportingExit = false;

  /// The server answered with a non-success status: no open shift now.
  bool _isNoOpenShift(Object e) {
    return e is DioException &&
        e.error is ApiException &&
        e.response?.statusCode == 200;
  }
}

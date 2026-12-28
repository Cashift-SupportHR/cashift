import 'package:froom/froom.dart';
import 'package:json_annotation/json_annotation.dart';

part 'geofence_exit_report.g.dart';

/// Exit report saved on the device before it is sent to
/// `POST /v1/Geofence/ReportExits`, and resent with the same
/// [clientEventId] until the server accepts it.
@entity
@JsonSerializable(ignoreUnannotated: false)
class GeofenceExitReport {
  @primaryKey
  @JsonKey(name: 'clientEventId')
  final String clientEventId;
  @JsonKey(name: 'workKind')
  final String? workKind;
  @JsonKey(name: 'workSessionId')
  final int? workSessionId;
  @JsonKey(name: 'occurredAtUtc')
  final String? occurredAtUtc;
  @JsonKey(name: 'latitude')
  final double? latitude;
  @JsonKey(name: 'longitude')
  final double? longitude;
  @JsonKey(name: 'accuracyMeters')
  final double? accuracyMeters;
  @JsonKey(name: 'isMockLocation')
  final bool? isMockLocation;
  @JsonKey(name: 'boundaryVersion')
  final int? boundaryVersion;

  GeofenceExitReport({
    required this.clientEventId,
    this.workKind,
    this.workSessionId,
    this.occurredAtUtc,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.isMockLocation,
    this.boundaryVersion,
  });

  factory GeofenceExitReport.fromJson(Map<String, dynamic> json) =>
      _$GeofenceExitReportFromJson(json);

  Map<String, dynamic> toJson() => _$GeofenceExitReportToJson(this);
}

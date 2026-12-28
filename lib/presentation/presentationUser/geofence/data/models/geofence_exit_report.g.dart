// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geofence_exit_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeofenceExitReport _$GeofenceExitReportFromJson(Map<String, dynamic> json) =>
    GeofenceExitReport(
      clientEventId: json['clientEventId'] as String,
      workKind: json['workKind'] as String?,
      workSessionId: (json['workSessionId'] as num?)?.toInt(),
      occurredAtUtc: json['occurredAtUtc'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      accuracyMeters: (json['accuracyMeters'] as num?)?.toDouble(),
      isMockLocation: json['isMockLocation'] as bool?,
      boundaryVersion: (json['boundaryVersion'] as num?)?.toInt(),
    );

Map<String, dynamic> _$GeofenceExitReportToJson(GeofenceExitReport instance) =>
    <String, dynamic>{
      'clientEventId': instance.clientEventId,
      'workKind': instance.workKind,
      'workSessionId': instance.workSessionId,
      'occurredAtUtc': instance.occurredAtUtc,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'accuracyMeters': instance.accuracyMeters,
      'isMockLocation': instance.isMockLocation,
      'boundaryVersion': instance.boundaryVersion,
    };

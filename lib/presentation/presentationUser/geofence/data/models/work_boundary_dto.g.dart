// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_boundary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorkBoundaryDto _$WorkBoundaryDtoFromJson(Map<String, dynamic> json) =>
    WorkBoundaryDto(
      workKind: json['workKind'] as String?,
      workSessionId: (json['workSessionId'] as num?)?.toInt(),
      projectId: (json['projectId'] as num?)?.toInt(),
      projectName: json['projectName'] as String?,
      monitor: json['monitor'] as bool?,
      points: (json['points'] as List<dynamic>?)
          ?.map((e) => BoundaryPointDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      exitToleranceMeters: (json['exitToleranceMeters'] as num?)?.toDouble(),
      boundaryVersion: (json['boundaryVersion'] as num?)?.toInt(),
    );

Map<String, dynamic> _$WorkBoundaryDtoToJson(WorkBoundaryDto instance) =>
    <String, dynamic>{
      'workKind': instance.workKind,
      'workSessionId': instance.workSessionId,
      'projectId': instance.projectId,
      'projectName': instance.projectName,
      'monitor': instance.monitor,
      'points': instance.points?.map((e) => e.toJson()).toList(),
      'exitToleranceMeters': instance.exitToleranceMeters,
      'boundaryVersion': instance.boundaryVersion,
    };

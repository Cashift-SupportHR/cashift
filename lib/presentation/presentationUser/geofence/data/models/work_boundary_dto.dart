import 'package:json_annotation/json_annotation.dart';

import 'boundary_point_dto.dart';

part 'work_boundary_dto.g.dart';

@JsonSerializable(ignoreUnannotated: false, explicitToJson: true)
class WorkBoundaryDto {
  @JsonKey(name: 'workKind')
  String? workKind;
  @JsonKey(name: 'workSessionId')
  int? workSessionId;
  @JsonKey(name: 'projectId')
  int? projectId;
  @JsonKey(name: 'projectName')
  String? projectName;
  @JsonKey(name: 'monitor')
  bool? monitor;
  @JsonKey(name: 'points')
  List<BoundaryPointDto>? points;
  @JsonKey(name: 'exitToleranceMeters')
  double? exitToleranceMeters;
  @JsonKey(name: 'boundaryVersion')
  int? boundaryVersion;

  WorkBoundaryDto({
    this.workKind,
    this.workSessionId,
    this.projectId,
    this.projectName,
    this.monitor,
    this.points,
    this.exitToleranceMeters,
    this.boundaryVersion,
  });

  /// Monitoring is required only when the server asks for it and the
  /// project has a drawn polygon (at least 3 vertices).
  bool isMonitored() => monitor == true && (points?.length ?? 0) >= 3;

  double getExitTolerance() => exitToleranceMeters ?? 50;

  factory WorkBoundaryDto.fromJson(Map<String, dynamic> json) =>
      _$WorkBoundaryDtoFromJson(json);

  /// Boundary of the open shift from the check-in / check-out `payload`.
  /// `null` when no shift is open, or when the server still returns the
  /// old payload (a text).
  static WorkBoundaryDto? fromPayload(dynamic payload) =>
      payload is Map<String, dynamic> ? WorkBoundaryDto.fromJson(payload) : null;

  Map<String, dynamic> toJson() => _$WorkBoundaryDtoToJson(this);
}

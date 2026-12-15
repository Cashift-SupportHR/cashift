import 'package:json_annotation/json_annotation.dart';

part 'boundary_point_dto.g.dart';

@JsonSerializable(ignoreUnannotated: false)
class BoundaryPointDto {
  @JsonKey(name: 'lat')
  double? lat;
  @JsonKey(name: 'lng')
  double? lng;

  BoundaryPointDto({this.lat, this.lng});

  factory BoundaryPointDto.fromJson(Map<String, dynamic> json) =>
      _$BoundaryPointDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BoundaryPointDtoToJson(this);
}

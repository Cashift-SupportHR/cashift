// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'boundary_point_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BoundaryPointDto _$BoundaryPointDtoFromJson(Map<String, dynamic> json) =>
    BoundaryPointDto(
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BoundaryPointDtoToJson(BoundaryPointDto instance) =>
    <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

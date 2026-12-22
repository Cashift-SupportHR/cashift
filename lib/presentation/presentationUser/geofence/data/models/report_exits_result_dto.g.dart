// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_exits_result_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportExitsResultDto _$ReportExitsResultDtoFromJson(
  Map<String, dynamic> json,
) => ReportExitsResultDto(
  recorded: (json['recorded'] as num?)?.toInt(),
  duplicates: (json['duplicates'] as num?)?.toInt(),
  rejected: json['rejected'] as List<dynamic>?,
);

Map<String, dynamic> _$ReportExitsResultDtoToJson(
  ReportExitsResultDto instance,
) => <String, dynamic>{
  'recorded': instance.recorded,
  'duplicates': instance.duplicates,
  'rejected': instance.rejected,
};

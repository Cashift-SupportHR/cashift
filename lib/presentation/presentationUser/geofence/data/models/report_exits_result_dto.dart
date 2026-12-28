import 'package:json_annotation/json_annotation.dart';

part 'report_exits_result_dto.g.dart';

@JsonSerializable(ignoreUnannotated: false)
class ReportExitsResultDto {
  @JsonKey(name: 'recorded')
  int? recorded;
  @JsonKey(name: 'duplicates')
  int? duplicates;
  @JsonKey(name: 'rejected')
  List<dynamic>? rejected;

  ReportExitsResultDto({this.recorded, this.duplicates, this.rejected});

  factory ReportExitsResultDto.fromJson(Map<String, dynamic> json) =>
      _$ReportExitsResultDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ReportExitsResultDtoToJson(this);
}

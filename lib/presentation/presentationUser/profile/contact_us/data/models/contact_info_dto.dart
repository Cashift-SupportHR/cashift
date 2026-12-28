import 'package:json_annotation/json_annotation.dart';

part 'contact_info_dto.g.dart';

@JsonSerializable(ignoreUnannotated: false)
class ContactInfoDto {
  @JsonKey(name: 'website')
  String? website;
  @JsonKey(name: 'email')
  String? email;
  @JsonKey(name: 'whatsAppNumber')
  String? whatsAppNumber;
  @JsonKey(name: 'whatsAppUrl')
  String? whatsAppUrl;

  ContactInfoDto({
    this.website,
    this.email,
    this.whatsAppNumber,
    this.whatsAppUrl,
  });

  factory ContactInfoDto.fromJson(Map<String, dynamic> json) =>
      _$ContactInfoDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ContactInfoDtoToJson(this);
}

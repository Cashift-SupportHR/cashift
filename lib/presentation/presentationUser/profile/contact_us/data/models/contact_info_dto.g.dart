// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_info_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactInfoDto _$ContactInfoDtoFromJson(Map<String, dynamic> json) =>
    ContactInfoDto(
      website: json['website'] as String?,
      email: json['email'] as String?,
      whatsAppNumber: json['whatsAppNumber'] as String?,
      whatsAppUrl: json['whatsAppUrl'] as String?,
    );

Map<String, dynamic> _$ContactInfoDtoToJson(ContactInfoDto instance) =>
    <String, dynamic>{
      'website': instance.website,
      'email': instance.email,
      'whatsAppNumber': instance.whatsAppNumber,
      'whatsAppUrl': instance.whatsAppUrl,
    };

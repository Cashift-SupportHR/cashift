// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_us_params.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ContactUsParams _$ContactUsParamsFromJson(Map<String, dynamic> json) =>
    ContactUsParams(
      companyName: json['companyName'] as String?,
      commercialRegistrationNumber:
          json['commercialRegistrationNumber'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      businessField: json['businessField'] as String?,
      notes: json['notes'] as String? ?? '',
      website: json['website'] as String? ?? '',
    );

Map<String, dynamic> _$ContactUsParamsToJson(ContactUsParams instance) =>
    <String, dynamic>{
      'companyName': instance.companyName,
      'commercialRegistrationNumber': instance.commercialRegistrationNumber,
      'phoneNumber': instance.phoneNumber,
      'businessField': instance.businessField,
      'notes': instance.notes,
      'website': instance.website,
    };

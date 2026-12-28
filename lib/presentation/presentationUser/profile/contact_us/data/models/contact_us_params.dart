import 'package:json_annotation/json_annotation.dart';

part 'contact_us_params.g.dart';

@JsonSerializable(ignoreUnannotated: false)
class ContactUsParams {
  @JsonKey(name: 'companyName')
  String? companyName;
  @JsonKey(name: 'commercialRegistrationNumber')
  String? commercialRegistrationNumber;
  @JsonKey(name: 'phoneNumber')
  String? phoneNumber;
  @JsonKey(name: 'businessField')
  String? businessField;
  @JsonKey(name: 'notes')
  String? notes;
  @JsonKey(name: 'website')
  String? website;

  ContactUsParams({
    this.companyName,
    this.commercialRegistrationNumber,
    this.phoneNumber,
    this.businessField,
    this.notes = '',
    this.website = '',
  });

  factory ContactUsParams.fromJson(Map<String, dynamic> json) =>
      _$ContactUsParamsFromJson(json);

  Map<String, dynamic> toJson() => _$ContactUsParamsToJson(this);
}

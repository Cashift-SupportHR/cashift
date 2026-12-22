import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:shiftapp/data/models/api_response.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/data_sources/contact_us_api_provider.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';

@injectable
class ContactUsRepository {
  final ContactUsAPI _api;

  ContactUsRepository(this._api);

  Future<ContactInfo?> fetchContactInfo() async {
    final response = await _api.fetchContactInfo();
    if (response.payload == null) return null;
    return ContactInfo.fromDto(response.payload!);
  }

  Future<ApiResponse> submitContactUs({
    required ContactUsParams params,
  }) async {
    final response = await _api.submitContactUs(params);
    return response;
  }
}

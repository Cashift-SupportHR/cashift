import 'package:injectable/injectable.dart';
import 'package:shiftapp/data/models/api_response.dart';
import 'package:shiftapp/network/source/user_endpoint.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_info_dto.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';

@injectable
class ContactUsAPI {
  final UserEndpoint api;

  ContactUsAPI({required this.api});

  Future<ApiResponse<ContactInfoDto>> fetchContactInfo() {
    return api.fetchContactInfo();
  }

  Future<ApiResponse> submitContactUs(ContactUsParams params) {
    return api.submitContactUs(params);
  }
}

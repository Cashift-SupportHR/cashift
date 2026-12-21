import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_info_dto.dart';

class ContactInfo {
  final String? website;
  final String? email;
  final String? whatsAppNumber;
  final String? whatsAppUrl;

  const ContactInfo({
    this.website,
    this.email,
    this.whatsAppNumber,
    this.whatsAppUrl,
  });

  String get trimmedWebsite => website?.trim() ?? '';
  String get trimmedEmail => email?.trim() ?? '';
  String get trimmedWhatsAppUrl => whatsAppUrl?.trim() ?? '';
  String get trimmedWhatsAppNumber => whatsAppNumber?.trim() ?? '';

  String get whatsAppDisplayValue =>
      trimmedWhatsAppNumber.isNotEmpty ? trimmedWhatsAppNumber : trimmedWhatsAppUrl;

  bool get hasWebsite => trimmedWebsite.isNotEmpty;
  bool get hasEmail => trimmedEmail.isNotEmpty;
  bool get hasWhatsApp => trimmedWhatsAppUrl.isNotEmpty;
  bool get hasAnyChannel => hasWebsite || hasEmail || hasWhatsApp;

  factory ContactInfo.fromDto(ContactInfoDto dto) {
    return ContactInfo(
      website: dto.website,
      email: dto.email,
      whatsAppNumber: dto.whatsAppNumber,
      whatsAppUrl: dto.whatsAppUrl,
    );
  }
}

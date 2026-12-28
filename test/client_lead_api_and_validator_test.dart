import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shiftapp/data/models/api_response.dart';
import 'package:shiftapp/network/source/user_endpoint.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/data_sources/contact_us_api_provider.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_info_dto.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/repositories/contact_us_repository.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';
import 'package:shiftapp/presentation/presentationUser/resources/validation.dart';

class MockUserEndpoint extends Mock implements UserEndpoint {}

void main() {
  setUpAll(() {
    registerFallbackValue(ContactUsParams());
  });

  group('Validation (Contact Us)', () {
    test('isValidCommercialRegistration validates Saudi CR format & Arabic digits', () {
      expect(Validation.isValidCommercialRegistration('1010123456'), isTrue);
      expect(Validation.isValidCommercialRegistration('2050123456'), isTrue);
      expect(Validation.isValidCommercialRegistration('3010123456'), isTrue);
      expect(Validation.isValidCommercialRegistration('4030123456'), isTrue);
      expect(Validation.isValidCommercialRegistration('5010123456'), isTrue);
      expect(Validation.isValidCommercialRegistration('7001234567'), isTrue);
      expect(Validation.isValidCommercialRegistration('1010 123-456'), isTrue);
      expect(Validation.isValidCommercialRegistration('١٠١٠١٢٣٤٥٦'), isTrue);

      expect(Validation.isValidCommercialRegistration(''), isFalse);
      expect(Validation.isValidCommercialRegistration('0010123456'), isFalse);
      expect(Validation.isValidCommercialRegistration('6010123456'), isFalse);
      expect(Validation.isValidCommercialRegistration('8010123456'), isFalse);
      expect(Validation.isValidCommercialRegistration('9010123456'), isFalse);
      expect(Validation.isValidCommercialRegistration('101012345'), isFalse);
      expect(Validation.isValidCommercialRegistration('10101234567'), isFalse);
      expect(Validation.isValidCommercialRegistration('101012345A'), isFalse);
    });

    test('isValidPhone handles default local format and allowCountryCode', () {
      // Default (login/signup): only 05/5 formats
      expect(Validation.isValidPhone('0501234567'), isTrue);
      expect(Validation.isValidPhone('501234567'), isTrue);
      expect(Validation.isValidPhone('٠٥٠ ١٢٣-٤٥٦٧'), isTrue);
      expect(Validation.isValidPhone('+966501234567'), isFalse);
      expect(Validation.isValidPhone('966551234567'), isFalse);

      // With allowCountryCode (Contact Us / ClientLeads)
      expect(Validation.isValidPhone('+966501234567', allowCountryCode: true), isTrue);
      expect(Validation.isValidPhone('966551234567', allowCountryCode: true), isTrue);
      expect(Validation.isValidPhone('0501234567', allowCountryCode: true), isTrue);
      expect(Validation.isValidPhone('501234567', allowCountryCode: true), isTrue);
      expect(Validation.isValidPhone('+966 50 123-4567', allowCountryCode: true), isTrue);
      expect(Validation.isValidPhone('٠٥٠ ١٢٣ ٤٥٦٧', allowCountryCode: true), isTrue);

      // Invalid in both modes
      expect(Validation.isValidPhone('', allowCountryCode: true), isFalse);
      expect(Validation.isValidPhone('0401234567', allowCountryCode: true), isFalse);
      expect(Validation.isValidPhone('050123456', allowCountryCode: true), isFalse);
      expect(Validation.isValidPhone('05012345678', allowCountryCode: true), isFalse);
      expect(Validation.isValidPhone('0111234567', allowCountryCode: true), isFalse);
      expect(Validation.isValidPhone('05012345AB', allowCountryCode: true), isFalse);
    });
  });

  group('ContactUsParams', () {
    test('toJson includes all keys and keeps website honeypot empty', () {
      final params = ContactUsParams(
        companyName: 'Cashift Co',
        commercialRegistrationNumber: '1010123456',
        phoneNumber: '0501234567',
        businessField: 'Logistics',
      );

      expect(params.toJson(), {
        'companyName': 'Cashift Co',
        'commercialRegistrationNumber': '1010123456',
        'phoneNumber': '0501234567',
        'businessField': 'Logistics',
        'notes': '',
        'website': '',
      });
    });
  });

  group('ContactInfoDto & ContactInfo', () {
    test('parses full contact channels', () {
      final dto = ContactInfoDto.fromJson({
        'website': 'https://cashift.com.sa',
        'email': 'info@cashift.com.sa',
        'whatsAppNumber': '+966500000000',
        'whatsAppUrl': 'https://wa.me/966500000000',
      });
      final info = ContactInfo.fromDto(dto);

      expect(info.hasWebsite, isTrue);
      expect(info.hasEmail, isTrue);
      expect(info.hasWhatsApp, isTrue);
      expect(info.hasAnyChannel, isTrue);
    });

    test('hides WhatsApp when whatsAppUrl is null or blank', () {
      final info = ContactInfo.fromDto(
        ContactInfoDto(
          website: 'https://cashift.com.sa',
          email: 'info@cashift.com.sa',
          whatsAppNumber: null,
          whatsAppUrl: null,
        ),
      );
      expect(info.hasWhatsApp, isFalse);
      expect(info.hasEmail, isTrue);
      expect(info.hasWebsite, isTrue);
      expect(info.hasAnyChannel, isTrue);

      final blankUrlInfo = ContactInfo.fromDto(
        ContactInfoDto(
          whatsAppNumber: '+966500000000',
          whatsAppUrl: '   ',
        ),
      );
      expect(blankUrlInfo.hasWhatsApp, isFalse);
      expect(blankUrlInfo.hasAnyChannel, isFalse);
    });

    test('hasAnyChannel is false when all fields are null', () {
      final info = ContactInfo.fromDto(ContactInfoDto());
      expect(info.hasWebsite, isFalse);
      expect(info.hasEmail, isFalse);
      expect(info.hasWhatsApp, isFalse);
      expect(info.hasAnyChannel, isFalse);
    });
  });

  group('ContactUsRepository', () {
    late MockUserEndpoint mockEndpoint;
    late ContactUsAPI api;
    late ContactUsRepository repository;

    setUp(() {
      mockEndpoint = MockUserEndpoint();
      api = ContactUsAPI(api: mockEndpoint);
      repository = ContactUsRepository(api);
    });

    test('fetchContactInfo returns ContactInfo on valid ApiResponse', () async {
      when(() => mockEndpoint.fetchContactInfo()).thenAnswer(
        (_) async => ApiResponse<ContactInfoDto>(
          status: 'success',
          message: '',
          payload: ContactInfoDto(
            website: 'https://example.com',
            email: 'info@example.com',
            whatsAppNumber: '+966500000000',
            whatsAppUrl: 'https://wa.me/966500000000',
          ),
        ),
      );

      final result = await repository.fetchContactInfo();
      expect(result, isNotNull);
      expect(result!.email, 'info@example.com');
      expect(result.hasWhatsApp, isTrue);
    });

    test('fetchContactInfo returns null when payload is null', () async {
      when(() => mockEndpoint.fetchContactInfo()).thenAnswer(
        (_) async => ApiResponse<ContactInfoDto>(
          status: 'success',
          payload: null,
        ),
      );

      final result = await repository.fetchContactInfo();
      expect(result, isNull);
    });

    test('fetchContactInfo propagates error when endpoint throws', () async {
      when(() => mockEndpoint.fetchContactInfo())
          .thenThrow(Exception('Invalid response format'));

      await expectLater(
        () => repository.fetchContactInfo(),
        throwsA(isA<Exception>()),
      );
    });

    test('submitContactUs delegates to UserEndpoint and returns ApiResponse', () async {
      final params = ContactUsParams(
        companyName: 'Test Co',
        commercialRegistrationNumber: '1010123456',
        phoneNumber: '0501234567',
        businessField: 'Retail',
      );
      when(() => mockEndpoint.submitContactUs(params)).thenAnswer(
        (_) async => ApiResponse(
          status: 'success',
          message: 'Received',
        ),
      );

      final result = await repository.submitContactUs(params: params);
      expect(result.isSuccessfully(), isTrue);
      expect(result.message, 'Received');
      verify(() => mockEndpoint.submitContactUs(params)).called(1);
    });
  });
}

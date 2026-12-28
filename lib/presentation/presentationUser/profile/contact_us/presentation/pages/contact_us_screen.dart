import 'package:shiftapp/extensions/extensions.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/data/models/contact_us_params.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/presentation/widgets/contact_us_channels_card.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_section_header.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/presentationUser/resources/validation.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/text_field/build_text_field_item.dart';
import 'package:shiftapp/utils/app_icons.dart';

// ignore: must_be_immutable
class ContactUsScreen extends BaseStatelessWidget {
  final ContactInfo? contactInfo;
  final Function(ContactUsParams params) onSubmit;

  ContactUsScreen({
    Key? key,
    required this.contactInfo,
    required this.onSubmit,
  }) : super(key: key);

  final _formKey = GlobalKey<FormState>();
  final companyNameController = TextEditingController();
  final crNumberController = TextEditingController();
  final phoneController = TextEditingController();
  final businessFieldController = TextEditingController();
  final notesController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBackground,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header(context),
            body(),
          ],
        ),
      ),
    );
  }

  Stack header(BuildContext context) {
    return Stack(
      children: [
        topBanner(context),
        heroCard(),
      ],
    );
  }

  Container topBanner(BuildContext context) {
    final canPop = Navigator.canPop(context);
    return Container(
      height: 108,
      width: double.infinity,
      decoration: Decorations.createRectangleDecorationOnlyBottom(),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: canPop
                    ? IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  strings.request_our_services,
                  style: kTextMedium.copyWith(color: kWhiteF2, fontSize: 16),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 44, height: 44),
            ],
          ),
        ),
      ),
    );
  }

  Padding heroCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 58, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: Decorations.boxDecorationShadowBorder(radius: 14),
        child: Row(
          children: [
            kBuildCircleShape(
              size: 52,
              color: kGreen_EF,
              colorBorder: kPrimary.withValues(alpha: 0.28),
              child: const Icon(
                Icons.business_center_rounded,
                color: kPrimary,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.request_our_services_for_companies,
                    style: kTextBold.copyWith(
                      color: kFontDarkGreen,
                      fontSize: 15,
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    strings.request_our_services_subtitle,
                    style: kTextRegular.copyWith(
                      color: kBattleShipGrey,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Padding body() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileSectionHeader(title: strings.client_lead_form_title),
          formCard(),
          if (contactInfo != null && contactInfo!.hasAnyChannel)
            channelsSection(),
        ],
      ),
    );
  }

  Container formCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      decoration: Decorations.boxDecorationShadowBorder(radius: 14),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            companyNameField(),
            crNumberField(),
            phoneField(),
            businessField(),
            notesField(),
            submitButton(),
          ],
        ),
      ),
    );
  }

  BuildTextFieldItem companyNameField() {
    return BuildTextFieldItem(
      title: strings.client_lead_company_name,
      isRequired: true,
      hintText: strings.client_lead_company_name_hint,
      prefixIcon: AppIcons.buildingsOutline,
      controller: companyNameController,
      keyboardType: TextInputType.text,
      heightSizedBox: 14,
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.length < 2 || trimmed.length > 200) {
          return strings.client_lead_company_name_error;
        }
        return null;
      },
    );
  }

  BuildTextFieldItem crNumberField() {
    return BuildTextFieldItem(
      title: strings.client_lead_cr_number,
      isRequired: true,
      hintText: strings.client_lead_cr_number_hint,
      prefixIcon: AppIcons.id,
      controller: crNumberController,
      keyboardType: TextInputType.number,
      heightSizedBox: 14,
      validator: (value) {
        if (value.isNullOrEmpty() ||
            !Validation.isValidCommercialRegistration(value!)) {
          return strings.client_lead_cr_number_error;
        }
        return null;
      },
    );
  }

  BuildTextFieldItem phoneField() {
    return BuildTextFieldItem(
      title: strings.client_lead_phone,
      isRequired: true,
      hintText: strings.client_lead_phone_hint,
      prefixIcon: AppIcons.phoneOutline,
      controller: phoneController,
      keyboardType: TextInputType.phone,
      heightSizedBox: 14,
      validator: (value) {
        if (value.isNullOrEmpty() ||
            !Validation.isValidPhone(value!, allowCountryCode: true)) {
          return strings.client_lead_phone_error;
        }
        return null;
      },
    );
  }

  BuildTextFieldItem businessField() {
    return BuildTextFieldItem(
      title: strings.client_lead_business_field,
      isRequired: true,
      hintText: strings.client_lead_business_field_hint,
      prefixIcon: AppIcons.workOutline,
      controller: businessFieldController,
      keyboardType: TextInputType.text,
      heightSizedBox: 14,
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.length < 2 || trimmed.length > 150) {
          return strings.client_lead_business_field_error;
        }
        return null;
      },
    );
  }

  BuildTextFieldItem notesField() {
    return BuildTextFieldItem(
      title: strings.client_lead_notes,
      isRequired: false,
      hintText: strings.client_lead_notes_hint,
      prefixIcon: AppIcons.writeNotesOutline,
      controller: notesController,
      keyboardType: TextInputType.multiline,
      minLines: 3,
      heightSizedBox: 18,
      validator: (value) {
        final trimmed = value?.trim() ?? '';
        if (trimmed.isNotEmpty && trimmed.length > 1000) {
          return strings.client_lead_notes_error;
        }
        return null;
      },
    );
  }

  AppCupertinoButton submitButton() {
    return AppCupertinoButton(
      onPressed: onSubmitPressed,
      text: strings.submit_service_request,
      elevation: 0,
      backgroundColor: kPrimary,
      radius: BorderRadius.circular(10),
      padding: const EdgeInsets.symmetric(vertical: 13),
    );
  }

  Column channelsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        ContactUsChannelsCard(contactInfo: contactInfo!),
      ],
    );
  }

  void onSubmitPressed() {
    if (!_formKey.currentState!.validate()) return;
    onSubmit(
      ContactUsParams(
        companyName: companyNameController.text.trim(),
        commercialRegistrationNumber: crNumberController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        businessField: businessFieldController.text.trim(),
        notes: notesController.text.trim(),
        website: '',
      ),
    );
  }
}

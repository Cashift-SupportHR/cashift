import 'package:shiftapp/generated/assets.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/domain/entities/contact_info.dart';
import 'package:shiftapp/presentation/presentationUser/profile/contact_us/presentation/widgets/contact_us_channel_row.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_grouped_card.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_section_header.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/utils/app_utils.dart';

// ignore: must_be_immutable
class ContactUsChannelsCard extends BaseStatelessWidget {
  final ContactInfo contactInfo;

  ContactUsChannelsCard({
    Key? key,
    required this.contactInfo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!contactInfo.hasAnyChannel) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(title: strings.contact_us_direct_channels),
        ProfileGroupedCard(
          children: [
            if (contactInfo.hasEmail) emailRow(context),
            if (contactInfo.hasWebsite) websiteRow(),
            if (contactInfo.hasWhatsApp) whatsAppRow(),
          ],
        ),
      ],
    );
  }

  ContactUsChannelRow emailRow(BuildContext context) {
    final email = contactInfo.trimmedEmail;
    return ContactUsChannelRow(
      icon: kLoadSvgInCirclePath(
        Assets.imagesEmail,
        width: 15,
        height: 15,
        color: kPrimary,
      ),
      label: strings.email,
      value: email,
      trailingIcon: Icons.copy_rounded,
      onTap: () => AppUtils.launchEmail(email: email),
      onTrailingTap: () => AppUtils.copyToClipboard(context, email),
    );
  }

  ContactUsChannelRow websiteRow() {
    final website = contactInfo.trimmedWebsite;
    return ContactUsChannelRow(
      icon: const Icon(
        Icons.language_rounded,
        color: kPrimary,
        size: 18,
      ),
      label: strings.website,
      value: website,
      trailingIcon: Icons.arrow_forward_ios_rounded,
      trailingIconColor: kCoolGrey,
      trailingIconSize: 13,
      onTap: () => AppUtils.launchExternalUrl(Uri.parse(website)),
    );
  }

  ContactUsChannelRow whatsAppRow() {
    return ContactUsChannelRow(
      icon: Image.asset(
        Assets.imagesWhatsapp,
        width: 18,
        height: 18,
        color: kPrimary,
      ),
      label: strings.whatsapp,
      value: contactInfo.whatsAppDisplayValue,
      trailingIcon: Icons.arrow_forward_ios_rounded,
      trailingIconColor: kCoolGrey,
      trailingIconSize: 13,
      onTap: () => AppUtils.launchExternalUrl(
        Uri.parse(contactInfo.trimmedWhatsAppUrl),
      ),
    );
  }
}

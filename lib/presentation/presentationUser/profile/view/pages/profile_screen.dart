import 'package:shiftapp/config.dart';
import 'package:shiftapp/data/repositories/local/local_repository.dart';
import 'package:shiftapp/domain/entities/account/user.dart';
import 'package:shiftapp/domain/entities/profile/profile_menu_item_data.dart';
import 'package:shiftapp/domain/entities/profile/profile_section_data.dart';
import 'package:shiftapp/generated/assets.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';
import 'package:shiftapp/presentation/presentationUser/common/common_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/bloc/profile_ui_state.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_header_card.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_section_card.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/request_services_card.dart';
import 'package:shiftapp/utils/app_icons.dart';
import 'package:shiftapp/utils/app_images.dart';

import '../../../../../main_index.dart';

export 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_image_picker.dart'
    show ProfileImagePicker;

// ignore: must_be_immutable
class ProfileScreen extends BaseStatelessWidget {
  final Function(ProfileUiState state) onUpdateState;
  final ProfileInitialize profileData;

  ProfileScreen({
    Key? key,
    required ProfileInitialize user,
    required this.onUpdateState,
  })  : profileData = user,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = profileData.user;
    return Container(
      color: kBackground,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeaderCard(
              user: user,
              onPickImage: (file) =>
                  onUpdateState(UpdateProfilePictureState(file)),
            ),
            body(context, user),
          ],
        ),
      ),
    );
  }

  Padding body(BuildContext context, User user) {
    final sections = buildSections(context, user);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < sections.length; i++) ...[
            ProfileSectionCard(section: sections[i]),
            SizedBox(height: i == sections.length - 1 ? 10 : 18),
          ],
          deleteAccountButton(),
          const SizedBox(height: 2),
          appVersionLabel(),
        ],
      ),
    );
  }

  List<ProfileSectionData> buildSections(BuildContext context, User user) {
    return [
      personalSection(context, user),
      workSection(context),
      settingsSection(context),
      servicesSection(),
    ];
  }

  ProfileSectionData personalSection(BuildContext context, User user) {
    return ProfileSectionData(
      title: strings.profile_personal_section,
      items: [
        ProfileMenuItemData(
          title: strings.resume,
          subtitle: strings.profile_resume_subtitle,
          icon: kLoadSvgInCirclePath(
            Assets.imagesProfile,
            width: 20,
            height: 20,
            color: kPrimary,
          ),
          onTap: () => Navigator.pushNamed(context, Routes.cv),
        ),
        ProfileMenuItemData(
          title: strings.add_face_print,
          subtitle: strings.profile_face_print_subtitle,
          icon: kLoadSvgInCirclePath(
            AppIcons.face_recognition_outline,
            width: 20,
            height: 20,
            color: kPrimary,
          ),
          onTap: () => Navigator.pushNamed(
            context,
            Routes.faceRecognitionPage,
            arguments: user,
          ),
        ),
        ProfileMenuItemData(
          title: strings.favorite_places,
          subtitle: strings.profile_places_subtitle,
          icon: kLoadSvgInCirclePath(
            Assets.chashiftImagesLocation,
            width: 20,
            height: 20,
            color: kPrimary,
          ),
          onTap: () => Navigator.pushNamed(context, Routes.addresses),
        ),
        ProfileMenuItemData(
          title: strings.attachments,
          subtitle: strings.profile_attachments_subtitle,
          icon: Image.asset(
            AppImages.attachmentEmp,
            width: 20,
            height: 20,
            color: kPrimary,
          ),
          onTap: () => Navigator.pushNamed(
            context,
            Routes.employeeAttachmentPage,
            arguments: user.id,
          ),
        ),
      ],
    );
  }

  ProfileSectionData workSection(BuildContext context) {
    final faceDetectionEnabled =
        profileData.accountServices.isAllowFaceRecognition == true;
    return ProfileSectionData(
      title: strings.profile_work_section,
      items: [
        ProfileMenuItemData(
          title: strings.working_hours,
          subtitle: strings.profile_working_hours_subtitle,
          icon: kLoadSvgInCirclePath(
            Assets.shiftappImagesTimer,
            width: 20,
            height: 20,
            color: kPrimary,
          ),
          onTap: () => navigateWorkingHours(context),
        ),
        ProfileMenuItemData(
          title: strings.requests,
          subtitle: strings.profile_requests_subtitle,
          icon: const Icon(
            Icons.assignment_outlined,
            color: kPrimary,
            size: 21,
          ),
          onTap: () => onRequestsPressed(context, faceDetectionEnabled),
        ),
        ProfileMenuItemData(
          title: strings.activity_log_title,
          subtitle: strings.profile_activity_subtitle,
          icon: const Icon(
            Icons.history_toggle_off_outlined,
            color: kPrimary,
            size: 22,
          ),
          onTap: () => Navigator.pushNamed(context, Routes.activitylog),
        ),
      ],
    );
  }

  ProfileSectionData settingsSection(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return ProfileSectionData(
      title: strings.general_settings,
      items: [
        ProfileMenuItemData(
          title: strings.change_language_label,
          icon: const Icon(
            Icons.language_outlined,
            color: kPrimary,
            size: 20,
          ),
          trailing: languageChip(isArabic),
          onTap: () => onToggleLanguagePressed(context),
        ),
        ProfileMenuItemData(
          title: strings.logout,
          icon: kLoadSvgInCirclePath(
            Assets.imagesLogout,
            width: 19,
            height: 19,
            color: kLipStick,
          ),
          iconBackgroundColor: kLipStick.withValues(alpha: 0.12),
          titleColor: kLipStick,
          onTap: () => onUpdateState(LogoutState()),
        ),
      ],
    );
  }

  ProfileSectionData servicesSection() {
    return ProfileSectionData(
      title: strings.request_our_services,
      child: RequestServicesCard(),
    );
  }

  Container languageChip(bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: Decorations.decorationOnlyRadius(
        color: kGreen_EF,
        radius: 20,
      ),
      child: Text(
        isArabic ? 'العربية' : 'English',
        style: kTextMedium.copyWith(
          fontSize: 12,
          color: kPrimary,
          height: 1.1,
        ),
      ),
    );
  }

  Center deleteAccountButton() {
    return Center(
      child: TextButton.icon(
        onPressed: () => onUpdateState(DeleteAccountState()),
        style: TextButton.styleFrom(
          foregroundColor: kLipStick.withValues(alpha: 0.8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        ),
        icon: kLoadSvgInCirclePath(
          AppIcons.deleteOutline,
          width: 17,
          height: 17,
          color: kLipStick.withValues(alpha: 0.8),
        ),
        label: Text(
          strings.delete_account,
          style: kTextMedium.copyWith(
            fontSize: 13,
            color: kLipStick.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }

  Center appVersionLabel() {
    return Center(
      child: Text(
        'v${Config.AppVersion}',
        style: kTextRegular.copyWith(fontSize: 12, color: kCoolGrey),
      ),
    );
  }

  Future<void> onRequestsPressed(
    BuildContext context,
    bool faceDetectionEnabled,
  ) async {
    if (faceDetectionEnabled) {
      final matching = await checkFaceRecognition(context);
      if (matching && context.mounted) {
        Navigator.pushNamed(context, Routes.requestsUserPage);
      }
      return;
    }
    Navigator.pushNamed(context, Routes.requestsUserPage);
  }

  void onToggleLanguagePressed(BuildContext context) {
    if (getIt.isRegistered<LocalRepository>()) {
      getIt.get<LocalRepository>().toggleLanguage();
      RestartWidget.restartApp(context);
    }
  }

  void navigateBankAccount(BuildContext context) {
    Navigator.pushNamed(context, Routes.bankAccountPage);
  }

  void navigatePhoneWalletAccount(BuildContext context) {
    Navigator.pushNamed(context, Routes.phoneWalletsPage);
  }

  void navigateAttendance(BuildContext context) {
    Navigator.pushNamed(context, Routes.attendancePage);
  }

  void navigateWorkingHours(BuildContext context) {
    Navigator.pushNamed(context, Routes.appliedOffersPage);
  }
}

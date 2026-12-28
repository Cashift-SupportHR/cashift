import 'dart:io';

import 'package:shiftapp/data/repositories/local/local_repository.dart';
import 'package:shiftapp/domain/entities/account/user.dart';
import 'package:shiftapp/presentation/adminFeatures/di/injector.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/dropdown_language.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_image_picker.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ProfileHeaderCard extends BaseStatelessWidget {
  final User user;
  final ValueChanged<File> onPickImage;

  ProfileHeaderCard({
    Key? key,
    required this.user,
    required this.onPickImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        topBanner(context),
        userCard(),
      ],
    );
  }

  Container topBanner(BuildContext context) {
    final canPop = Navigator.canPop(context);
    final hasLocalRepo = getIt.isRegistered<LocalRepository>();
    return Container(
      height: 112,
      width: double.infinity,
      decoration: Decorations.createRectangleDecorationOnlyBottom(),
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 60,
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
                  strings.profile,
                  style: kTextMedium.copyWith(color: kWhiteF2, fontSize: 16),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              languageAction(hasLocalRepo),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox languageAction(bool hasLocalRepo) {
    return SizedBox(
      width: 60,
      height: 44,
      child: Center(
        child: hasLocalRepo
            ? DropdownLanguage(
                color: Colors.white,
                horizontalPadding: 4,
              )
            : const Icon(
                Icons.language_outlined,
                color: Colors.white,
                size: 22,
              ),
      ),
    );
  }

  Padding userCard() {
    final displayName = (user.name ?? '').trim();
    final initial = displayName.isNotEmpty ? displayName.characters.first : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 62, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: Decorations.boxDecorationShadowBorder(radius: 14),
        child: Row(
          children: [
            ProfileImagePicker(
              onPickImage: onPickImage,
              imagePath: user.getImagePath(),
              fallbackInitial: initial,
            ),
            const SizedBox(width: 14),
            Expanded(child: userInfo(displayName)),
          ],
        ),
      ),
    );
  }

  Column userInfo(String displayName) {
    final displayPhone = (user.phone ?? '').trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          displayName,
          style: kTextBold.copyWith(
            color: kFontDarkGreen,
            fontSize: 16,
            height: 1.25,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (displayPhone.isNotEmpty) ...[
          const SizedBox(height: 3),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              displayPhone,
              style: kTextRegular.copyWith(
                color: kBattleShipGrey,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (user.isCompeleteProfile == true) ...[
          const SizedBox(height: 7),
          completeProfileBadge(),
        ],
      ],
    );
  }

  Container completeProfileBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: Decorations.boxDecorationBorder(
        color: kGreen_EF,
        radius: 20,
        borderWidth: 0.7,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: kPrimary,
            size: 14,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              strings.profile_complete_badge,
              style: kTextMedium.copyWith(
                color: kPrimary,
                fontSize: 12,
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:shiftapp/core/services/routes.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class RequestServicesCard extends BaseStatelessWidget {
  final String? title;
  final String? subtitle;
  final VoidCallback? onTap;

  RequestServicesCard({
    Key? key,
    this.title,
    this.subtitle,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Decorations.boxDecorationShadowBorder(radius: 12),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap ?? () => onCardPressed(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                leadingIcon(),
                const SizedBox(width: 12),
                Expanded(child: titleAndSubtitle()),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: kPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget leadingIcon() {
    return kBuildCircleShape(
      size: 38,
      color: kPrimary,
      colorBorder: kPrimary,
      child: const Center(
        child: Icon(
          Icons.business_center_outlined,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }

  Column titleAndSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title ?? strings.request_our_services_for_companies,
          style: kTextMedium.copyWith(
            fontSize: 13.5,
            color: kFontDarkGreen,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle ?? strings.request_our_services_subtitle,
          style: kTextRegular.copyWith(
            fontSize: 12,
            color: kGreen_7A,
            height: 1.25,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  void onCardPressed(BuildContext context) {
    Navigator.pushNamed(context, Routes.contactUsPage);
  }
}

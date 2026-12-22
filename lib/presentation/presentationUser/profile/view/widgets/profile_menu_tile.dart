import 'package:shiftapp/domain/entities/profile/profile_menu_item_data.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ProfileMenuTile extends BaseStatelessWidget {
  final String title;
  final String? subtitle;
  final Widget icon;
  final Color iconBackgroundColor;
  final Widget? trailing;
  final Color? titleColor;
  final VoidCallback onTap;

  ProfileMenuTile({
    Key? key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconBackgroundColor = kGreen_EF,
    this.trailing,
    this.titleColor,
    required this.onTap,
  }) : super(key: key);

  ProfileMenuTile.fromData(
    ProfileMenuItemData data, {
    Key? key,
  })  : title = data.title,
        subtitle = data.subtitle,
        icon = data.icon,
        iconBackgroundColor = data.iconBackgroundColor,
        trailing = data.trailing,
        titleColor = data.titleColor,
        onTap = data.onTap,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            leadingIcon(),
            const SizedBox(width: 12),
            Expanded(child: titleAndSubtitle()),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
            const SizedBox(width: 6),
            arrowIcon(),
          ],
        ),
      ),
    );
  }

  Widget leadingIcon() {
    return kBuildCircleShape(
      size: 38,
      color: iconBackgroundColor,
      colorBorder: iconBackgroundColor,
      child: Center(child: icon),
    );
  }

  Column titleAndSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: kTextMedium.copyWith(
            fontSize: 14,
            color: titleColor ?? kFontDarkGreen,
            height: 1.25,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: kTextRegular.copyWith(
              fontSize: 12,
              color: kGreen_7A,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }

  Icon arrowIcon() {
    return Icon(
      Icons.arrow_forward_ios_rounded,
      size: 13,
      color: titleColor != null
          ? titleColor!.withValues(alpha: 0.65)
          : kCoolGrey,
    );
  }
}

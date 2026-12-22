import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ContactUsChannelRow extends BaseStatelessWidget {
  final Widget icon;
  final String label;
  final String value;
  final IconData trailingIcon;
  final Color? trailingIconColor;
  final double trailingIconSize;
  final VoidCallback onTap;
  final VoidCallback? onTrailingTap;

  ContactUsChannelRow({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    required this.trailingIcon,
    this.trailingIconColor,
    this.trailingIconSize = 16,
    required this.onTap,
    this.onTrailingTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            leadingIcon(),
            const SizedBox(width: 10),
            Expanded(child: labelAndValue()),
            const SizedBox(width: 8),
            trailingButton(),
          ],
        ),
      ),
    );
  }

  Widget leadingIcon() {
    return kBuildCircleShape(
      size: 32,
      color: kGreen_EF,
      colorBorder: kGreen_EF,
      child: Center(child: icon),
    );
  }

  Column labelAndValue() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: kTextRegular.copyWith(
            fontSize: 12,
            color: kGreen_7A,
            height: 1.15,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 1),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: kTextMedium.copyWith(
              fontSize: 13,
              color: kFontDarkGreen,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  InkWell trailingButton() {
    return InkWell(
      onTap: onTrailingTap ?? onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          trailingIcon,
          size: trailingIconSize,
          color: trailingIconColor ?? kPrimary,
        ),
      ),
    );
  }
}

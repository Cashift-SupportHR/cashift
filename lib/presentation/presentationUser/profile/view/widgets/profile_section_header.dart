import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ProfileSectionHeader extends BaseStatelessWidget {
  final String title;

  ProfileSectionHeader({
    Key? key,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 2, bottom: 6),
      child: UnderlineText(
        text: title,
        textStyle: kTextMedium.copyWith(fontSize: 16, color: kPrimary),
      ),
    );
  }
}

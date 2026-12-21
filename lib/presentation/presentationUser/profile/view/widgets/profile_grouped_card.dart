import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ProfileGroupedCard extends BaseStatelessWidget {
  final List<Widget> children;

  ProfileGroupedCard({
    Key? key,
    required this.children,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Decorations.boxDecorationShadowBorder(radius: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) itemDivider(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Divider itemDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: kGrey_F3,
      indent: 62,
      endIndent: 14,
    );
  }
}

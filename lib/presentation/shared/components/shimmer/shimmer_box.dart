import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ShimmerBox extends BaseStatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final BoxShape shape;
  final Color color;

  ShimmerBox({
    Key? key,
    this.width,
    required this.height,
    this.radius = 8,
    this.shape = BoxShape.rectangle,
    this.color = kGrey_EB,
  }) : super(key: key);

  ShimmerBox.circle({
    Key? key,
    required double size,
    this.color = kGrey_EB,
  })  : width = size,
        height = size,
        radius = size / 2,
        shape = BoxShape.circle,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: shape,
        borderRadius:
            shape == BoxShape.circle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}

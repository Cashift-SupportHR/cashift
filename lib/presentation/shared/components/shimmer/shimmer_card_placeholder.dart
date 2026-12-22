import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ShimmerCardPlaceholder extends BaseStatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  ShimmerCardPlaceholder({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: Decorations.boxDecorationShadowBorder(radius: radius),
      child: child,
    );
  }
}

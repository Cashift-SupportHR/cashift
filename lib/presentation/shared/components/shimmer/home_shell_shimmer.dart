import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/overview_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';

// ignore: must_be_immutable
class HomeShellShimmer extends BaseStatelessWidget {
  HomeShellShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(child: OverviewShimmer()),
      bottomNavigationBar: bottomNavPlaceholder(),
    );
  }

  Container bottomNavPlaceholder() {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: Decorations.boxDecorationShadowBorder(radius: 0),
      child: AppShimmer(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (var i = 0; i < 5; i++) navItemPlaceholder(),
          ],
        ),
      ),
    );
  }

  Column navItemPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ShimmerBox.circle(size: 24),
        const SizedBox(height: 6),
        ShimmerBox(width: 40, height: 9, radius: 4),
      ],
    );
  }
}

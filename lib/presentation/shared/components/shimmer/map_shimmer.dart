import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_card_placeholder.dart';

// ignore: must_be_immutable
class MapShimmer extends BaseStatelessWidget {
  MapShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBackground,
      child: AppShimmer(
        child: Stack(
          children: [
            mapCanvas(),
            searchBarOverlay(),
            bottomOfferOverlay(),
          ],
        ),
      ),
    );
  }

  Widget mapCanvas() {
    return Positioned.fill(
      child: Container(
        color: kGrey_F3,
        child: Stack(
          children: [
            Positioned(top: 180, left: 60, child: ShimmerBox.circle(size: 28)),
            Positioned(top: 260, right: 80, child: ShimmerBox.circle(size: 36)),
            Positioned(top: 340, left: 150, child: ShimmerBox.circle(size: 24)),
            Positioned(top: 420, right: 140, child: ShimmerBox.circle(size: 32)),
          ],
        ),
      ),
    );
  }

  Positioned searchBarOverlay() {
    return Positioned(
      top: 52,
      left: 16,
      right: 16,
      child: ShimmerCardPlaceholder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        radius: 12,
        child: Row(
          children: [
            ShimmerBox.circle(size: 24),
            const SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 14, radius: 6)),
            const SizedBox(width: 12),
            ShimmerBox(width: 28, height: 28, radius: 8),
          ],
        ),
      ),
    );
  }

  Positioned bottomOfferOverlay() {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: ShimmerCardPlaceholder(
        radius: 14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ShimmerBox(width: 50, height: 50, radius: 10),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 130, height: 14, radius: 6),
                      const SizedBox(height: 8),
                      ShimmerBox(width: 180, height: 12, radius: 6),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ShimmerBox(width: double.infinity, height: 42, radius: 10),
          ],
        ),
      ),
    );
  }
}

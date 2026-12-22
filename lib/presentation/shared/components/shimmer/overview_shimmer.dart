import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_card_placeholder.dart';

// ignore: must_be_immutable
class OverviewShimmer extends BaseStatelessWidget {
  OverviewShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBackground,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              headerSection(),
              const SizedBox(height: 20),
              featuredOfferCard(),
              const SizedBox(height: 16),
              featuredOfferCard(),
            ],
          ),
        ),
      ),
    );
  }

  Column headerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 190, height: 22, radius: 6),
        const SizedBox(height: 8),
        ShimmerBox(width: 130, height: 14, radius: 6),
      ],
    );
  }

  ShimmerCardPlaceholder featuredOfferCard() {
    return ShimmerCardPlaceholder(
      radius: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cardTitleRow(),
          const SizedBox(height: 16),
          ShimmerBox(width: 180, height: 12, radius: 6),
          const SizedBox(height: 10),
          ShimmerBox(width: 240, height: 12, radius: 6),
          const SizedBox(height: 16),
          chipsRow(),
          const SizedBox(height: 18),
          actionsRow(),
        ],
      ),
    );
  }

  Row cardTitleRow() {
    return Row(
      children: [
        ShimmerBox(width: 56, height: 56, radius: 12),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 140, height: 16, radius: 6),
              const SizedBox(height: 8),
              ShimmerBox(width: 190, height: 12, radius: 6),
            ],
          ),
        ),
      ],
    );
  }

  Row chipsRow() {
    return Row(
      children: [
        ShimmerBox(width: 72, height: 28, radius: 8),
        const SizedBox(width: 8),
        ShimmerBox(width: 84, height: 28, radius: 8),
        const SizedBox(width: 8),
        ShimmerBox(width: 72, height: 28, radius: 8),
      ],
    );
  }

  Row actionsRow() {
    return Row(
      children: [
        Expanded(child: ShimmerBox(height: 44, radius: 10)),
        const SizedBox(width: 10),
        ShimmerBox(width: 44, height: 44, radius: 10),
        const SizedBox(width: 8),
        ShimmerBox(width: 44, height: 44, radius: 10),
      ],
    );
  }
}

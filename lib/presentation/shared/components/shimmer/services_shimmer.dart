import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_card_placeholder.dart';

// ignore: must_be_immutable
class ServicesShimmer extends BaseStatelessWidget {
  ServicesShimmer({Key? key}) : super(key: key);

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
              sectionTitle(),
              const SizedBox(height: 14),
              servicesGrid(6),
              const SizedBox(height: 22),
              sectionTitle(),
              const SizedBox(height: 14),
              servicesGrid(4),
            ],
          ),
        ),
      ),
    );
  }

  ShimmerBox sectionTitle() {
    return ShimmerBox(width: 130, height: 18, radius: 6);
  }

  GridView servicesGrid(int count) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.45,
      ),
      itemBuilder: (context, index) => serviceCard(),
    );
  }

  ShimmerCardPlaceholder serviceCard() {
    return ShimmerCardPlaceholder(
      padding: const EdgeInsets.all(14),
      radius: 12,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShimmerBox.circle(size: 40),
          const SizedBox(height: 10),
          ShimmerBox(width: 84, height: 12, radius: 6),
        ],
      ),
    );
  }
}

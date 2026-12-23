import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_card_placeholder.dart';

// ignore: must_be_immutable
class WalletShimmer extends BaseStatelessWidget {
  WalletShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kBackground,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              balanceHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    quickActionsRow(),
                    const SizedBox(height: 22),
                    ShimmerBox(width: 140, height: 16, radius: 6),
                    const SizedBox(height: 12),
                    for (var i = 0; i < 4; i++) ...[
                      transactionCard(),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Stack balanceHeader() {
    return Stack(
      children: [
        Container(
          height: 118,
          width: double.infinity,
          decoration: Decorations.createRectangleDecorationOnlyBottom(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 62, 16, 0),
          child: ShimmerCardPlaceholder(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            child: Column(
              children: [
                ShimmerBox(width: 100, height: 12, radius: 6),
                const SizedBox(height: 10),
                ShimmerBox(width: 160, height: 28, radius: 8),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: ShimmerBox(height: 36, radius: 10)),
                    const SizedBox(width: 12),
                    Expanded(child: ShimmerBox(height: 36, radius: 10)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Row quickActionsRow() {
    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: ShimmerCardPlaceholder(
              padding: const EdgeInsets.symmetric(vertical: 14),
              radius: 12,
              child: Column(
                children: [
                  ShimmerBox.circle(size: 36),
                  const SizedBox(height: 8),
                  ShimmerBox(width: 56, height: 10, radius: 6),
                ],
              ),
            ),
          ),
          if (i < 2) const SizedBox(width: 10),
        ],
      ],
    );
  }

  ShimmerCardPlaceholder transactionCard() {
    return ShimmerCardPlaceholder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 12,
      child: Row(
        children: [
          ShimmerBox.circle(size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 130, height: 13, radius: 6),
                const SizedBox(height: 7),
                ShimmerBox(width: 90, height: 11, radius: 6),
              ],
            ),
          ),
          ShimmerBox(width: 58, height: 16, radius: 6),
        ],
      ),
    );
  }
}

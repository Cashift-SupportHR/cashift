import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/app_shimmer.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_box.dart';
import 'package:shiftapp/presentation/shared/components/shimmer/shimmer_card_placeholder.dart';

// ignore: must_be_immutable
class ProfileShimmer extends BaseStatelessWidget {
  ProfileShimmer({Key? key}) : super(key: key);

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
              headerSection(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    sectionBlock(4),
                    const SizedBox(height: 18),
                    sectionBlock(3),
                    const SizedBox(height: 18),
                    sectionBlock(2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Stack headerSection() {
    return Stack(
      children: [
        Container(
          height: 112,
          width: double.infinity,
          decoration: Decorations.createRectangleDecorationOnlyBottom(),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 62, 16, 0),
          child: ShimmerCardPlaceholder(
            radius: 14,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                ShimmerBox.circle(size: 62),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(width: 140, height: 16, radius: 6),
                      const SizedBox(height: 8),
                      ShimmerBox(width: 100, height: 12, radius: 6),
                      const SizedBox(height: 10),
                      ShimmerBox(width: 96, height: 22, radius: 12),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Column sectionBlock(int itemCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(width: 120, height: 16, radius: 6),
        const SizedBox(height: 10),
        ShimmerCardPlaceholder(
          radius: 12,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < itemCount; i++) ...[
                menuRowPlaceholder(),
                if (i < itemCount - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: kGrey_F3,
                    indent: 62,
                    endIndent: 14,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Padding menuRowPlaceholder() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          ShimmerBox.circle(size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 120, height: 13, radius: 6),
                const SizedBox(height: 6),
                ShimmerBox(width: 160, height: 10, radius: 6),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ShimmerBox(width: 12, height: 12, radius: 4),
        ],
      ),
    );
  }
}

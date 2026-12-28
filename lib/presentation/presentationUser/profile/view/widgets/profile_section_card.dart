import 'package:shiftapp/domain/entities/profile/profile_section_data.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_grouped_card.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_menu_tile.dart';
import 'package:shiftapp/presentation/presentationUser/profile/view/widgets/profile_section_header.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';

// ignore: must_be_immutable
class ProfileSectionCard extends BaseStatelessWidget {
  final ProfileSectionData section;

  ProfileSectionCard({
    Key? key,
    required this.section,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfileSectionHeader(title: section.title),
        section.child ?? groupedItems(),
      ],
    );
  }

  ProfileGroupedCard groupedItems() {
    return ProfileGroupedCard(
      children: [
        for (final item in section.items) ProfileMenuTile.fromData(item),
      ],
    );
  }
}

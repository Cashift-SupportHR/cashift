import 'dart:io';

import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';
import 'package:shiftapp/presentation/presentationUser/resources/constants.dart';
import 'package:shiftapp/presentation/shared/components/index.dart';
import 'package:shiftapp/utils/app_utils.dart';

// ignore: must_be_immutable
class ProfileImagePicker extends BaseStatelessWidget {
  final ValueChanged<File> onPickImage;
  final String imagePath;
  final String fallbackInitial;

  ProfileImagePicker({
    Key? key,
    required this.onPickImage,
    required this.imagePath,
    this.fallbackInitial = '',
  }) : super(key: key);

  File? _file;

  bool get _hasValidNetworkImage {
    final trimmed = imagePath.trim();
    return trimmed.isNotEmpty &&
        !trimmed.endsWith('/null') &&
        !trimmed.endsWith('null') &&
        !trimmed.endsWith('/');
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setState) {
        return InkWell(
          onTap: () => onPickImagePressed(context, setState),
          borderRadius: BorderRadius.circular(34),
          child: SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                avatarCircle(),
                cameraBadge(),
              ],
            ),
          ),
        );
      },
    );
  }

  Container avatarCircle() {
    return Container(
      width: 62,
      height: 62,
      decoration: Decorations.boxDecorationBorderShape(
        color: kGreen_EF,
        borderColor: kPrimary.withValues(alpha: 0.35),
        borderWidth: 1.5,
      ),
      child: ClipOval(child: avatarImage()),
    );
  }

  Widget avatarImage() {
    if (_file != null) {
      return kBuildCircleImageFromFile(_file!, size: 62);
    }
    if (_hasValidNetworkImage) {
      return kBuildCircleImage(
        imagePath,
        size: 62,
        padding: EdgeInsets.zero,
        border: 0,
        fit: BoxFit.cover,
        showFullImage: false,
      );
    }
    return fallbackAvatar();
  }

  Widget fallbackAvatar() {
    if (fallbackInitial.isNotEmpty) {
      return Center(
        child: Text(
          fallbackInitial,
          style: kTextBold.copyWith(color: kPrimary, fontSize: 23, height: 1),
        ),
      );
    }
    return const Center(
      child: Icon(Icons.person_rounded, color: kPrimary, size: 30),
    );
  }

  PositionedDirectional cameraBadge() {
    return PositionedDirectional(
      bottom: 0,
      end: 0,
      child: Container(
        width: 22,
        height: 22,
        decoration: Decorations.boxDecorationBorderShape(
          color: kPrimary,
          borderColor: Colors.white,
          borderWidth: 1.5,
        ),
        child: const Icon(
          Icons.camera_alt_rounded,
          size: 12,
          color: Colors.white,
        ),
      ),
    );
  }

  void onPickImagePressed(
    BuildContext context,
    StateSetter setState,
  ) {
    AppUtils.showImagePicker(
      context,
      onPicker: (file) {
        if (!context.mounted) return;
        setState(() {
          _file = file;
        });
        onPickImage(file);
      },
    );
  }
}

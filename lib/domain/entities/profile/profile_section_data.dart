import 'package:flutter/material.dart';
import 'package:shiftapp/domain/entities/profile/profile_menu_item_data.dart';

class ProfileSectionData {
  final String title;
  final List<ProfileMenuItemData> items;
  final Widget? child;

  const ProfileSectionData({
    required this.title,
    this.items = const [],
    this.child,
  });
}

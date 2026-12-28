import 'package:flutter/material.dart';
import 'package:shiftapp/presentation/presentationUser/resources/colors.dart';

class ProfileMenuItemData {
  final String title;
  final String? subtitle;
  final Widget icon;
  final Color iconBackgroundColor;
  final Widget? trailing;
  final Color? titleColor;
  final VoidCallback onTap;

  const ProfileMenuItemData({
    required this.title,
    this.subtitle,
    required this.icon,
    this.iconBackgroundColor = kGreen_EF,
    this.trailing,
    this.titleColor,
    required this.onTap,
  });
}

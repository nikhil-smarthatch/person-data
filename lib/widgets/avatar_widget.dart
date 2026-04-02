import 'dart:io';
import 'package:flutter/material.dart';
import '../models/person.dart';
import '../utils/colors.dart';
import '../utils/helpers.dart';

class AvatarWidget extends StatelessWidget {
  final Person? person;
  final String? initials;
  final String? photoPath;
  final double radius;
  final Color? backgroundColor;
  final bool showBorder;
  final VoidCallback? onTap;
  final String? heroTag;

  const AvatarWidget({
    super.key,
    this.person,
    this.initials,
    this.photoPath,
    this.radius = 32,
    this.backgroundColor,
    this.showBorder = false,
    this.onTap,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? 
        (person != null ? Helpers.stringToColor(person!.name) : AppColors.primary);
    final textColor = Helpers.getContrastingTextColor(bgColor);
    final displayInitials = initials ?? person?.initials ?? '?';
    final displayPhotoPath = photoPath ?? person?.photoPath;

    Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: bgColor,
      backgroundImage: displayPhotoPath != null && File(displayPhotoPath).existsSync()
          ? FileImage(File(displayPhotoPath))
          : null,
      child: displayPhotoPath == null || !File(displayPhotoPath).existsSync()
          ? Text(
              displayInitials,
              style: TextStyle(
                color: textColor,
                fontSize: radius * 0.5,
                fontWeight: FontWeight.w600,
              ),
            )
          : null,
    );

    if (showBorder) {
      avatar = Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: avatar,
      );
    }

    if (heroTag != null) {
      avatar = Hero(
        tag: heroTag!,
        child: avatar,
      );
    }

    if (onTap != null) {
      avatar = GestureDetector(
        onTap: onTap,
        child: avatar,
      );
    }

    return avatar;
  }
}

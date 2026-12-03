import 'dart:io';

import 'package:depi_final_project/services/profile_photo_service.dart';
import 'package:flutter/material.dart';

/// Round avatar: the [file] photo, or the empty "no photo" silhouette
/// (white person on light grey) when [file] is null.
class ProfileAvatarView extends StatelessWidget {
  final File? file;
  final double radius;

  const ProfileAvatarView({super.key, this.file, this.radius = 20});

  static const Color _emptyBackground = Color(0xFFD3D3D3);

  @override
  Widget build(BuildContext context) {
    if (file != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _emptyBackground,
        backgroundImage: FileImage(file!),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _emptyBackground,
      child: Icon(Icons.person, size: radius * 1.5, color: Colors.white),
    );
  }
}

/// The signed-in user's avatar. Updates by itself when the photo changes.
class ProfileAvatar extends StatelessWidget {
  final double radius;

  const ProfileAvatar({super.key, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<File?>(
      valueListenable: ProfilePhotoService.instance.photo,
      builder: (context, file, _) =>
          ProfileAvatarView(file: file, radius: radius),
    );
  }
}

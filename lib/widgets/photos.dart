import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/storage_urls.dart';
import '../profile/avatar.dart';

/// An equipment photo from Storage, or a camera outline when there is none (or offline).
class EquipmentPhoto extends ConsumerWidget {
  const EquipmentPhoto({super.key, this.path, this.width, this.height = 84, this.radius = 8});

  final String? path;
  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = path == null ? null : ref.watch(signedUrlProvider(('equipment-photos', path!))).value;
    final placeholder = Icon(
      Icons.photo_camera_outlined,
      size: height.isFinite ? height * 0.32 : 28,
      color: const Color(0xFFC0C6D0),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        color: const Color(0xFFF2F4F7),
        alignment: Alignment.center,
        child: url == null
            ? placeholder
            : Image.network(
                url,
                width: width,
                height: height,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

/// [Avatar] for a profile whose photo lives in the avatars bucket.
class PersonAvatar extends ConsumerWidget {
  const PersonAvatar({super.key, required this.name, this.avatarPath, this.size = 40});

  final String name;
  final String? avatarPath;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = avatarPath == null ? null : ref.watch(signedUrlProvider(('avatars', avatarPath!))).value;
    return Avatar(url: url, name: name, size: size);
  }
}

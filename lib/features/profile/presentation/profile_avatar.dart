import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../domain/account_profile.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    required this.name,
    this.photo,
    this.size = 72,
    super.key,
  });
  final String name;
  final Uint8List? photo;
  final double size;
  @override
  Widget build(BuildContext context) {
    Widget initials() => ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Text(
          profileInitials(name),
          style: TextStyle(
            fontSize: size * .3,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: photo == null
            ? initials()
            : Image.memory(
                photo!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => initials(),
              ),
      ),
    );
  }
}

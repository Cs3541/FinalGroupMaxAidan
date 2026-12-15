import 'package:material_ui/material_ui.dart';

import 'package:finalprojectfall2026/models/auth_repository.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.user, this.radius = 28});
  final UserProfile user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final photo = user.photo;
    return CircleAvatar(
      radius: radius,
      backgroundColor: cs.primaryContainer,
      foregroundColor: cs.onPrimaryContainer,
      backgroundImage: photo == null ? null : MemoryImage(photo),
      child: photo != null
          ? null
          : user.isGuest
              ? Icon(Icons.person_outline, size: radius)
              : Text(user.initials,
                  style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.w600)),
    );
  }
}

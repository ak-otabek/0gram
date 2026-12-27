import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.user,
    this.radius = 26,
    this.showOnline = false,
  });

  final AppUser? user;
  final double radius;
  final bool showOnline;

  static const _palette = [
    Color(0xFFE17076),
    Color(0xFF7BC862),
    Color(0xFF65AADD),
    Color(0xFFA695E7),
    Color(0xFFEE7AAE),
    Color(0xFF6EC9CB),
    Color(0xFFFAA74A),
  ];

  @override
  Widget build(BuildContext context) {
    final u = user;
    final color = _palette[(u?.uid.hashCode ?? 0).abs() % _palette.length];
    final hasPhoto = u != null && u.photoUrl.isNotEmpty;

    final circle = CircleAvatar(
      radius: radius,
      backgroundColor: color,
      backgroundImage:
          hasPhoto ? CachedNetworkImageProvider(u.photoUrl) : null,
      child: hasPhoto
          ? null
          : Text(
              u?.initials ?? '',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: radius * 0.75,
              ),
            ),
    );

    if (!showOnline || u == null || !u.isOnline) return circle;

    return Stack(
      children: [
        circle,
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            width: radius * 0.55,
            height: radius * 0.55,
            decoration: BoxDecoration(
              color: const Color(0xFF4CD964),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.surface,
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// 8 built-in flat avatars (colored circle + emoji for now; swap for
/// character illustrations later).
class AvatarDef {
  const AvatarDef({required this.emoji, required this.color});

  final String emoji;
  final Color color;
}

const kAvatars = <AvatarDef>[
  AvatarDef(emoji: '🦊', color: Color(0xFFFFE0CC)),
  AvatarDef(emoji: '🐼', color: Color(0xFFE5E5E5)),
  AvatarDef(emoji: '🦁', color: Color(0xFFFFF1C2)),
  AvatarDef(emoji: '🐸', color: Color(0xFFDCF5C8)),
  AvatarDef(emoji: '🐰', color: Color(0xFFFAD9E6)),
  AvatarDef(emoji: '🦉', color: AppColors.primaryLight),
  AvatarDef(emoji: '🐧', color: Color(0xFFD4EDFC)),
  AvatarDef(emoji: '🦄', color: Color(0xFFEADCF9)),
];

/// Circle avatar for the given index.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({super.key, required this.index, this.size = 88});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatar = kAvatars[index % kAvatars.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: avatar.color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(avatar.emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

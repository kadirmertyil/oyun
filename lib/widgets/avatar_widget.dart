import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models/character.dart';

/// Yuvarlak avatar — id'ye göre AvatarCatalog'dan ikon/renk çeker.
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    super.key,
    required this.avatarId,
    this.size = 48,
    this.border = true,
    this.borderColor,
  });

  final String avatarId;
  final double size;
  final bool border;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final av = AvatarCatalog.byId(avatarId)!;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [av.color, av.color.withOpacity(0.6)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
        border: border ? Border.all(color: borderColor ?? Colors.white.withOpacity(0.3), width: 2) : null,
        boxShadow: [
          BoxShadow(color: av.color.withOpacity(0.3), blurRadius: 12, spreadRadius: -2),
        ],
      ),
      child: Icon(av.icon, color: Colors.white, size: size * 0.5),
    );
  }
}

/// Karakter portresi (oyun ekranı yan paneli için).
class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({super.key, required this.characterId, this.size = 56});
  final String characterId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = CharacterCatalog.byId(characterId)!;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.color, AppColors.panel]),
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: c.color.withOpacity(0.6), width: 2),
        boxShadow: [BoxShadow(color: c.color.withOpacity(0.4), blurRadius: 14, spreadRadius: -2)],
      ),
      child: Icon(c.icon, color: Colors.white, size: size * 0.55),
    );
  }
}

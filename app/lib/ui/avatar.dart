import 'dart:io';

import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import 'theme.dart';

({Color fill, Color text, Color border}) avatarColors(FamilySide side, {bool deceased = false, bool isMe = false}) {
  if (isMe) return (fill: Palette.green, text: Colors.white, border: Palette.greenRing);
  if (deceased) return (fill: Palette.deceasedFill, text: Palette.inkSoft, border: Palette.deceasedBorder);
  return switch (side) {
    FamilySide.father => (fill: Palette.fatherFill, text: Palette.ink, border: Colors.white),
    FamilySide.mother => (fill: Palette.motherFill, text: Palette.ink, border: Colors.white),
    FamilySide.own => (fill: Palette.ownFill, text: Palette.ink, border: Colors.white),
    FamilySide.none => (fill: Palette.deceasedFill, text: Palette.ink, border: Colors.white),
  };
}

class PersonAvatar extends ConsumerWidget {
  const PersonAvatar({super.key, required this.person, this.size = 44, this.side, this.isMe = false});

  final Person person;
  final double size;
  final FamilySide? side;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(photoStorageProvider);
    final c = avatarColors(side ?? FamilySide.none, deceased: person.isDeceased, isMe: isMe);
    final faceId = person.profileFaceId;
    final file = faceId == null ? null : File(storage.avatarPath(faceId));
    final hasImage = file != null && file.existsSync();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.fill,
        border: Border.all(color: c.border, width: isMe ? 3 : 2),
        image: hasImage ? DecorationImage(image: FileImage(file), fit: BoxFit.cover) : null,
      ),
      alignment: Alignment.center,
      child: hasImage
          ? null
          : Text(
              person.initials,
              style: TextStyle(fontSize: size * 0.32, fontWeight: FontWeight.w600, color: c.text),
            ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 8),
        child: Row(
          children: [
            Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
            ?trailing,
          ],
        ),
      );
}

void showError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
}

import 'package:flutter/material.dart';

import '../../data/models/surah.dart';

class SurahTile extends StatelessWidget {
  const SurahTile({
    super.key,
    required this.surah,
    required this.selected,
    required this.onTap,
  });

  final Surah surah;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = surah.meccan ? 'مكية' : 'مدنية';
    return ListTile(
      selected: selected,
      leading: CircleAvatar(child: Text('${surah.number}')),
      title: Text(
        surah.name,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${surah.englishName} - ${surah.ayahCount} آية - $type'),
      onTap: onTap,
    );
  }
}

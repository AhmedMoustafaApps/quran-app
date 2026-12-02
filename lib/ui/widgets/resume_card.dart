import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/settings/settings_cubit.dart';
import '../../cubits/settings/settings_state.dart';
import '../../cubits/surahs/surahs_cubit.dart';
import '../../data/models/surah.dart';

class ResumeCard extends StatelessWidget {
  const ResumeCard({super.key, required this.onOpen});

  final void Function(Surah surah, int ayah) onOpen;

  @override
  Widget build(BuildContext context) {
    final surahs = context.watch<SurahsCubit>().state.surahs;
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (a, b) =>
          a.lastSurah != b.lastSurah || a.lastAyah != b.lastAyah,
      builder: (context, settings) {
        final last = settings.lastSurah;
        if (last == null || last > surahs.length) {
          return const SizedBox.shrink();
        }
        final surah = surahs[last - 1];
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(
                'متابعة القراءة: ${surah.shortName} - آية ${settings.lastAyah}',
              ),
              onTap: () => onOpen(surah, settings.lastAyah),
            ),
          ),
        );
      },
    );
  }
}

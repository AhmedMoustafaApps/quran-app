import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/arabic_digits.dart';
import '../../cubits/audio/audio_cubit.dart';
import '../../cubits/audio/audio_state.dart';
import '../../cubits/settings/settings_cubit.dart';
import '../../cubits/settings/settings_state.dart';
import '../../data/models/ayah.dart';

class AyahCard extends StatelessWidget {
  const AyahCard({
    super.key,
    required this.surahNumber,
    required this.index,
    required this.ayah,
    required this.textStyle,
  });

  final int surahNumber;
  final int index;
  final Ayah ayah;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active =
        context.select<AudioCubit, bool>((c) => c.state.ayahIndex == index);
    final settings = context.read<SettingsCubit>();
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: active ? colors.primary : colors.outlineVariant,
          width: active ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => settings.saveProgress(surahNumber, ayah.numberInSurah),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ayah.text} \u06DD${toArabicDigits(ayah.numberInSurah)}',
                style: textStyle,
              ),
              BlocSelector<SettingsCubit, SettingsState, bool>(
                selector: (state) => state.showTranslation,
                builder: (context, show) {
                  final translation = ayah.translation;
                  if (!show || translation == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          translation,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ),
                  );
                },
              ),
              Row(
                children: [
                  BlocSelector<AudioCubit, AudioState, bool>(
                    selector: (state) => state.isAyahPlaying(index),
                    builder: (context, playing) => IconButton(
                      tooltip: 'استماع',
                      icon: Icon(
                        playing
                            ? Icons.pause_circle
                            : Icons.play_circle_outline,
                      ),
                      onPressed: () =>
                          context.read<AudioCubit>().toggleAyah(index),
                    ),
                  ),
                  BlocSelector<SettingsCubit, SettingsState, bool>(
                    selector: (state) =>
                        state.isBookmarked(surahNumber, ayah.numberInSurah),
                    builder: (context, bookmarked) => IconButton(
                      tooltip: 'علامة',
                      icon: Icon(
                        bookmarked ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      onPressed: () => settings.toggleBookmark(
                        surahNumber,
                        ayah.numberInSurah,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

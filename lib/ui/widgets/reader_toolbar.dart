import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants.dart';
import '../../cubits/audio/audio_cubit.dart';
import '../../cubits/audio/audio_state.dart';
import '../../cubits/settings/settings_cubit.dart';
import '../../cubits/settings/settings_state.dart';

class ReaderToolbar extends StatelessWidget {
  const ReaderToolbar({super.key, required this.surahNumber});

  final int surahNumber;

  @override
  Widget build(BuildContext context) {
    final settings = context.read<SettingsCubit>();
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            BlocBuilder<AudioCubit, AudioState>(
              builder: (context, audio) {
                final active = audio.surahMode && audio.playing;
                return TextButton.icon(
                  onPressed: audio.busy && audio.surahMode
                      ? null
                      : () => context.read<AudioCubit>().toggleSurah(
                            surahNumber,
                          ),
                  icon: Icon(active ? Icons.pause : Icons.play_arrow),
                  label: Text(active ? 'إيقاف مؤقت' : 'استماع للسورة'),
                );
              },
            ),
            IconButton(
              tooltip: 'تصغير الخط',
              icon: const Icon(Icons.text_decrease),
              onPressed: () => settings.changeFontSize(-fontStep),
            ),
            IconButton(
              tooltip: 'تكبير الخط',
              icon: const Icon(Icons.text_increase),
              onPressed: () => settings.changeFontSize(fontStep),
            ),
            BlocSelector<SettingsCubit, SettingsState, bool>(
              selector: (state) => state.showTranslation,
              builder: (context, show) => FilterChip(
                label: const Text('الترجمة'),
                selected: show,
                onSelected: (_) => settings.toggleTranslation(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AudioState {
  const AudioState({
    this.ayahIndex = -1,
    this.surahMode = false,
    this.playing = false,
    this.busy = false,
    this.errorCount = 0,
  });

  final int ayahIndex;
  final bool surahMode;
  final bool playing;
  final bool busy;
  final int errorCount;

  bool isAyahPlaying(int index) => ayahIndex == index && playing;

  AudioState copyWith({
    int? ayahIndex,
    bool? surahMode,
    bool? playing,
    bool? busy,
    int? errorCount,
  }) =>
      AudioState(
        ayahIndex: ayahIndex ?? this.ayahIndex,
        surahMode: surahMode ?? this.surahMode,
        playing: playing ?? this.playing,
        busy: busy ?? this.busy,
        errorCount: errorCount ?? this.errorCount,
      );
}

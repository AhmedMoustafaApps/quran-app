import '../../data/models/bookmark.dart';

class SettingsState {
  const SettingsState({
    required this.fontSize,
    required this.dark,
    required this.showTranslation,
    required this.bookmarks,
    required this.lastSurah,
    required this.lastAyah,
  });

  final double fontSize;
  final bool dark;
  final bool showTranslation;
  final Set<Bookmark> bookmarks;
  final int? lastSurah;
  final int lastAyah;

  bool isBookmarked(int surah, int ayah) =>
      bookmarks.contains(Bookmark(surah, ayah));

  SettingsState copyWith({
    double? fontSize,
    bool? dark,
    bool? showTranslation,
    Set<Bookmark>? bookmarks,
    int? lastSurah,
    int? lastAyah,
  }) =>
      SettingsState(
        fontSize: fontSize ?? this.fontSize,
        dark: dark ?? this.dark,
        showTranslation: showTranslation ?? this.showTranslation,
        bookmarks: bookmarks ?? this.bookmarks,
        lastSurah: lastSurah ?? this.lastSurah,
        lastAyah: lastAyah ?? this.lastAyah,
      );
}

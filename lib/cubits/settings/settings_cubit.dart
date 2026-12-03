import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants.dart';
import '../../data/models/bookmark.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._prefs) : super(_read(_prefs));

  final SharedPreferences _prefs;

  static SettingsState _read(SharedPreferences prefs) => SettingsState(
        fontSize: prefs.getDouble('fontSize') ?? defaultFontSize,
        dark: prefs.getBool('dark') ?? false,
        showTranslation: prefs.getBool('showTranslation') ?? false,
        bookmarks: {
          for (final value in prefs.getStringList('bookmarks') ?? <String>[])
            Bookmark.parse(value),
        },
        lastSurah: prefs.getInt('lastSurah'),
        lastAyah: prefs.getInt('lastAyah') ?? 1,
      );

  void changeFontSize(double delta) {
    final size = (state.fontSize + delta).clamp(minFontSize, maxFontSize);
    _prefs.setDouble('fontSize', size.toDouble());
    emit(state.copyWith(fontSize: size.toDouble()));
  }

  void toggleDark() {
    final value = !state.dark;
    _prefs.setBool('dark', value);
    emit(state.copyWith(dark: value));
  }

  void toggleTranslation() {
    final value = !state.showTranslation;
    _prefs.setBool('showTranslation', value);
    emit(state.copyWith(showTranslation: value));
  }

  void toggleBookmark(int surah, int ayah) {
    final bookmark = Bookmark(surah, ayah);
    final updated = {...state.bookmarks};
    if (!updated.remove(bookmark)) updated.add(bookmark);
    _prefs.setStringList('bookmarks', [for (final b in updated) b.encode()]);
    emit(state.copyWith(bookmarks: updated));
  }

  void saveProgress(int surah, int ayah) {
    _prefs.setInt('lastSurah', surah);
    _prefs.setInt('lastAyah', ayah);
    emit(state.copyWith(lastSurah: surah, lastAyah: ayah));
  }
}

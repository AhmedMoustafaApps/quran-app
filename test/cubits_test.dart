import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran_app/cubits/settings/settings_cubit.dart';
import 'package:quran_app/cubits/surahs/surahs_cubit.dart';
import 'package:quran_app/cubits/surahs/surahs_state.dart';
import 'package:quran_app/data/quran_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'surahs_fixture.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('surahs cubit loads and filters', () async {
    final client = MockClient(
      (_) async => http.Response('{"data": $surahsJson}', 200),
    );
    final cubit = SurahsCubit(QuranRepository(prefs, client));
    await cubit.load();
    expect(cubit.state.status, LoadStatus.success);
    expect(cubit.state.surahs.length, 114);
    cubit.search('2');
    expect(cubit.state.visible.single.number, 2);
    cubit.search('baqara');
    expect(cubit.state.visible.single.number, 2);
  });

  test('surahs cubit reports failure', () async {
    final client = MockClient((_) async => http.Response('error', 500));
    final cubit = SurahsCubit(QuranRepository(prefs, client));
    await cubit.load();
    expect(cubit.state.status, LoadStatus.failure);
  });

  test('settings cubit persists values', () async {
    final cubit = SettingsCubit(prefs);
    cubit.changeFontSize(4);
    cubit.toggleDark();
    cubit.toggleBookmark(2, 255);
    cubit.saveProgress(18, 10);
    expect(cubit.state.fontSize, 32);
    expect(cubit.state.isBookmarked(2, 255), isTrue);

    final restored = SettingsCubit(prefs);
    expect(restored.state.fontSize, 32);
    expect(restored.state.dark, isTrue);
    expect(restored.state.isBookmarked(2, 255), isTrue);
    expect(restored.state.lastSurah, 18);
    expect(restored.state.lastAyah, 10);

    restored.toggleBookmark(2, 255);
    expect(restored.state.isBookmarked(2, 255), isFalse);
  });
}

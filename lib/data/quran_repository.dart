import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import 'models/ayah.dart';
import 'models/surah.dart';

class QuranRepository {
  QuranRepository(this._prefs, this._client);

  final SharedPreferences _prefs;
  final http.Client _client;

  Future<dynamic> _fetch(String path, String cacheKey) async {
    final cached = _prefs.getString(cacheKey);
    if (cached != null) return jsonDecode(cached);
    final response = await _client.get(Uri.parse('$apiBase$path'));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}');
    }
    final data = jsonDecode(response.body)['data'];
    await _prefs.setString(cacheKey, jsonEncode(data));
    return data;
  }

  Future<List<Surah>> fetchSurahs() async {
    final data = await _fetch('/surah', 'surahs') as List;
    return data
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<List<Ayah>> fetchAyahs(int surah) async {
    final arabic =
        await _fetch('/surah/$surah/quran-uthmani', 'ar$surah') as Map;
    final translation = await _fetchTranslation(surah);
    final arabicAyahs = (arabic['ayahs'] as List).cast<Map<String, dynamic>>();
    return [
      for (var i = 0; i < arabicAyahs.length; i++)
        Ayah(
          globalNumber: arabicAyahs[i]['number'] as int,
          numberInSurah: arabicAyahs[i]['numberInSurah'] as int,
          text: _withoutBismillah(arabicAyahs[i]['text'] as String, surah, i),
          translation: translation?[i]['text'] as String?,
        ),
    ];
  }

  Future<List<Map<String, dynamic>>?> _fetchTranslation(int surah) async {
    try {
      final data = await _fetch(
          '/surah/$surah/$translationEdition', 'en$surah') as Map;
      return (data['ayahs'] as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  String _withoutBismillah(String text, int surah, int index) {
    if (index != 0 || surah == 1 || surah == 9) return text;
    final words = text.split(' ');
    return words.length > bismillahWordCount
        ? words.sublist(bismillahWordCount).join(' ')
        : text;
  }
}

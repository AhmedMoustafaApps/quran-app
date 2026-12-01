import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const _api = 'https://api.alquran.cloud/v1';
const _bismillahWords = 4;

class Surah {
  final int number;
  final String name;
  final String englishName;
  final String englishTranslation;
  final int ayahCount;
  final bool meccan;

  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishTranslation,
    required this.ayahCount,
    required this.meccan,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        number: j['number'] as int,
        name: j['name'] as String,
        englishName: j['englishName'] as String,
        englishTranslation: j['englishNameTranslation'] as String,
        ayahCount: j['numberOfAyahs'] as int,
        meccan: j['revelationType'] == 'Meccan',
      );

  /// Name without the leading word "سورة".
  String get shortName {
    final parts = name.split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : name;
  }
}

class Ayah {
  final int globalNumber;
  final int numberInSurah;
  final String text;
  final String? translation;

  const Ayah({
    required this.globalNumber,
    required this.numberInSurah,
    required this.text,
    this.translation,
  });
}

class QuranRepo {
  QuranRepo(this._prefs);
  final SharedPreferences _prefs;

  Future<dynamic> _get(String path, String cacheKey) async {
    final cached = _prefs.getString(cacheKey);
    if (cached != null) return jsonDecode(cached);
    final res = await http.get(Uri.parse('$_api$path'));
    if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
    final data = jsonDecode(res.body)['data'];
    await _prefs.setString(cacheKey, jsonEncode(data));
    return data;
  }

  Future<List<Surah>> surahs() async {
    final data = await _get('/surah', 'surahs') as List;
    return data
        .map((e) => Surah.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Ayah>> ayahs(int surah) async {
    final ar = await _get('/surah/$surah/quran-uthmani', 'ar$surah');
    Map<String, dynamic>? en;
    try {
      en = await _get('/surah/$surah/en.sahih', 'en$surah')
          as Map<String, dynamic>;
    } catch (_) {}
    final arAyahs = (ar['ayahs'] as List).cast<Map<String, dynamic>>();
    final enAyahs = (en?['ayahs'] as List?)?.cast<Map<String, dynamic>>();
    return [
      for (var i = 0; i < arAyahs.length; i++)
        Ayah(
          globalNumber: arAyahs[i]['number'] as int,
          numberInSurah: arAyahs[i]['numberInSurah'] as int,
          text: _stripBismillah(arAyahs[i]['text'] as String, surah, i),
          translation: enAyahs?[i]['text'] as String?,
        ),
    ];
  }

  /// The API prepends the basmala to the first ayah of most surahs.
  String _stripBismillah(String text, int surah, int index) {
    if (index != 0 || surah == 1 || surah == 9) return text;
    final words = text.split(' ');
    return words.length > _bismillahWords
        ? words.sublist(_bismillahWords).join(' ')
        : text;
  }
}

class Bookmark {
  final int surah;
  final int ayah;
  const Bookmark(this.surah, this.ayah);
  @override
  bool operator ==(Object other) =>
      other is Bookmark && other.surah == surah && other.ayah == ayah;
  @override
  int get hashCode => Object.hash(surah, ayah);
}

class Settings extends ChangeNotifier {
  Settings(this._prefs)
      : fontSize = _prefs.getDouble('fontSize') ?? 28,
        dark = _prefs.getBool('dark') ?? false,
        showTranslation = _prefs.getBool('showTr') ?? false,
        lastSurah = _prefs.getInt('lastSurah'),
        lastAyah = _prefs.getInt('lastAyah') ?? 1,
        bookmarks = {
          for (final s in _prefs.getStringList('bookmarks') ?? <String>[])
            Bookmark(int.parse(s.split(':')[0]), int.parse(s.split(':')[1])),
        };

  final SharedPreferences _prefs;
  double fontSize;
  bool dark;
  bool showTranslation;
  int? lastSurah;
  int lastAyah;
  final Set<Bookmark> bookmarks;

  void setFontSize(double v) {
    fontSize = v.clamp(18, 56).toDouble();
    _prefs.setDouble('fontSize', fontSize);
    notifyListeners();
  }

  void toggleDark() {
    dark = !dark;
    _prefs.setBool('dark', dark);
    notifyListeners();
  }

  void toggleTranslation() {
    showTranslation = !showTranslation;
    _prefs.setBool('showTr', showTranslation);
    notifyListeners();
  }

  void setLast(int surah, int ayah) {
    lastSurah = surah;
    lastAyah = ayah;
    _prefs.setInt('lastSurah', surah);
    _prefs.setInt('lastAyah', ayah);
  }

  bool isBookmarked(int surah, int ayah) =>
      bookmarks.contains(Bookmark(surah, ayah));

  void toggleBookmark(int surah, int ayah) {
    final b = Bookmark(surah, ayah);
    if (!bookmarks.remove(b)) bookmarks.add(b);
    _prefs.setStringList(
        'bookmarks', [for (final x in bookmarks) '${x.surah}:${x.ayah}']);
    notifyListeners();
  }
}

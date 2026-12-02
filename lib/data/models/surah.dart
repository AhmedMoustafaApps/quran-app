class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishTranslation,
    required this.ayahCount,
    required this.meccan,
  });

  factory Surah.fromJson(Map<String, dynamic> json) => Surah(
        number: json['number'] as int,
        name: json['name'] as String,
        englishName: json['englishName'] as String,
        englishTranslation: json['englishNameTranslation'] as String,
        ayahCount: json['numberOfAyahs'] as int,
        meccan: json['revelationType'] == 'Meccan',
      );

  final int number;
  final String name;
  final String englishName;
  final String englishTranslation;
  final int ayahCount;
  final bool meccan;

  String get shortName {
    final parts = name.split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : name;
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return number.toString() == q ||
        name.contains(q) ||
        englishName.toLowerCase().contains(q) ||
        englishTranslation.toLowerCase().contains(q);
  }
}

class Bookmark {
  const Bookmark(this.surah, this.ayah);

  factory Bookmark.parse(String value) {
    final parts = value.split(':');
    return Bookmark(int.parse(parts[0]), int.parse(parts[1]));
  }

  final int surah;
  final int ayah;

  String encode() => '$surah:$ayah';

  @override
  bool operator ==(Object other) =>
      other is Bookmark && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

class Ayah {
  const Ayah({
    required this.globalNumber,
    required this.numberInSurah,
    required this.text,
    this.translation,
  });

  final int globalNumber;
  final int numberInSurah;
  final String text;
  final String? translation;
}

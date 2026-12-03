import '../../data/models/surah.dart';

enum LoadStatus { loading, success, failure }

class SurahsState {
  const SurahsState({
    this.status = LoadStatus.loading,
    this.surahs = const [],
    this.query = '',
  });

  final LoadStatus status;
  final List<Surah> surahs;
  final String query;

  List<Surah> get visible =>
      surahs.where((s) => s.matches(query)).toList(growable: false);

  SurahsState copyWith({
    LoadStatus? status,
    List<Surah>? surahs,
    String? query,
  }) =>
      SurahsState(
        status: status ?? this.status,
        surahs: surahs ?? this.surahs,
        query: query ?? this.query,
      );
}

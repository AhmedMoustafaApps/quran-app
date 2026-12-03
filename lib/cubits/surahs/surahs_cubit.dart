import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/quran_repository.dart';
import 'surahs_state.dart';

class SurahsCubit extends Cubit<SurahsState> {
  SurahsCubit(this._repository) : super(const SurahsState());

  final QuranRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    try {
      final surahs = await _repository.fetchSurahs();
      emit(state.copyWith(status: LoadStatus.success, surahs: surahs));
    } catch (_) {
      emit(state.copyWith(status: LoadStatus.failure));
    }
  }

  void search(String query) => emit(state.copyWith(query: query));
}

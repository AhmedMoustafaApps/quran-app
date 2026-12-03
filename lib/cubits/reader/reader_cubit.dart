import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/quran_repository.dart';
import '../surahs/surahs_state.dart';
import 'reader_state.dart';

class ReaderCubit extends Cubit<ReaderState> {
  ReaderCubit(this._repository, this.surahNumber) : super(const ReaderState());

  final QuranRepository _repository;
  final int surahNumber;

  Future<void> load() async {
    emit(const ReaderState());
    try {
      final ayahs = await _repository.fetchAyahs(surahNumber);
      emit(ReaderState(status: LoadStatus.success, ayahs: ayahs));
    } catch (_) {
      emit(const ReaderState(status: LoadStatus.failure));
    }
  }
}

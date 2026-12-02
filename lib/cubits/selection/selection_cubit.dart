import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/surah.dart';

class SelectionState {
  const SelectionState({this.surah, this.startAyah});

  final Surah? surah;
  final int? startAyah;
}

class SelectionCubit extends Cubit<SelectionState> {
  SelectionCubit() : super(const SelectionState());

  void select(Surah surah, {int? ayah}) =>
      emit(SelectionState(surah: surah, startAyah: ayah));
}

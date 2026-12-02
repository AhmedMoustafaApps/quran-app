import '../../data/models/ayah.dart';
import '../surahs/surahs_state.dart';

class ReaderState {
  const ReaderState({
    this.status = LoadStatus.loading,
    this.ayahs = const [],
  });

  final LoadStatus status;
  final List<Ayah> ayahs;
}

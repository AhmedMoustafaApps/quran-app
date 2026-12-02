import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/constants.dart';
import '../../data/models/ayah.dart';
import 'audio_state.dart';

class AudioCubit extends Cubit<AudioState> {
  AudioCubit({AudioPlayer? player})
      : _player = player ?? AudioPlayer(),
        super(const AudioState()) {
    _subscriptions = [
      _player.playerStateStream.listen(_onPlayerState),
    ];
  }

  final AudioPlayer _player;
  late final List<StreamSubscription<PlayerState>> _subscriptions;
  List<Ayah> _ayahs = const [];

  void attach(List<Ayah> ayahs) => _ayahs = ayahs;

  void _onPlayerState(PlayerState playerState) {
    if (isClosed) return;
    emit(state.copyWith(playing: playerState.playing));
    if (playerState.processingState == ProcessingState.completed &&
        !state.surahMode) {
      _playNext();
    }
  }

  Future<void> playAyah(int index) async {
    if (index < 0 || index >= _ayahs.length) return;
    emit(state.copyWith(ayahIndex: index, surahMode: false, busy: true));
    await _start('$ayahAudioBase/${_ayahs[index].globalNumber}.mp3');
  }

  Future<void> playSurah(int surahNumber) async {
    emit(state.copyWith(ayahIndex: -1, surahMode: true, busy: true));
    await _start('$surahAudioBase/$surahNumber.mp3');
  }

  Future<void> _start(String url) async {
    try {
      await _player.setUrl(url);
      unawaited(_player.play());
    } catch (_) {
      emit(state.copyWith(errorCount: state.errorCount + 1));
    }
    if (!isClosed) emit(state.copyWith(busy: false));
  }

  void _playNext() {
    final next = state.ayahIndex + 1;
    if (next < _ayahs.length) {
      playAyah(next);
    } else {
      emit(state.copyWith(ayahIndex: -1));
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> resume() => _player.play();

  Future<void> toggleAyah(int index) async {
    if (state.isAyahPlaying(index)) {
      await pause();
    } else {
      await playAyah(index);
    }
  }

  Future<void> toggleSurah(int surahNumber) async {
    if (state.surahMode && state.playing) {
      await pause();
    } else if (state.surahMode) {
      await resume();
    } else {
      await playSurah(surahNumber);
    }
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    return super.close();
  }
}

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
      _player.playingStream.listen(_onPlaying),
      _player.processingStateStream.distinct().listen(_onProcessing),
    ];
  }

  final AudioPlayer _player;
  late final List<StreamSubscription<Object>> _subscriptions;
  List<Ayah> _ayahs = const [];
  int _token = 0;
  int _armedToken = -1;

  void attach(List<Ayah> ayahs) => _ayahs = ayahs;

  void _onPlaying(bool playing) {
    if (isClosed) return;
    emit(state.copyWith(playing: playing));
  }

  void _onProcessing(ProcessingState processing) {
    if (isClosed || processing != ProcessingState.completed) return;
    if (state.surahMode || _armedToken != _token) return;
    _armedToken = -1;
    _playNext();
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
    final token = ++_token;
    _armedToken = -1;
    try {
      await _player.stop();
      if (token != _token) return;
      await _player.setUrl(url);
      if (token != _token) return;
      _armedToken = token;
      unawaited(_player.play());
    } catch (_) {
      if (token == _token) {
        emit(state.copyWith(errorCount: state.errorCount + 1));
      }
    }
    if (!isClosed && token == _token) emit(state.copyWith(busy: false));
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

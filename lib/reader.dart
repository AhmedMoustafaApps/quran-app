import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:just_audio/just_audio.dart';

import 'data.dart';

/// Reading view for one surah: text, optional translation, audio.
class ReaderView extends StatefulWidget {
  const ReaderView({
    super.key,
    required this.surah,
    required this.repo,
    required this.settings,
    this.startAyah,
  });

  final Surah surah;
  final QuranRepo repo;
  final Settings settings;
  final int? startAyah;

  @override
  State<ReaderView> createState() => _ReaderViewState();
}

class _ReaderViewState extends State<ReaderView> {
  final _player = AudioPlayer();
  final _scroll = ScrollController();
  late Future<List<Ayah>> _future;
  List<Ayah> _ayahs = const [];
  int _playing = -1; // index of ayah playing, -1 none
  bool _surahMode = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
    _player.processingStateStream.listen((s) {
      if (s == ProcessingState.completed && !_surahMode) _next();
    });
    _player.playerStateStream.listen((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(ReaderView old) {
    super.didUpdateWidget(old);
    if (old.surah.number != widget.surah.number) {
      _player.stop();
      _playing = -1;
      _surahMode = false;
      _load();
    }
  }

  void _load() {
    _future = widget.repo.ayahs(widget.surah.number).then((a) {
      _ayahs = a;
      return a;
    });
    final start = widget.startAyah;
    if (start != null && start > 1) {
      _future.then((_) => WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scroll.hasClients) {
              _scroll.jumpTo((_scroll.position.maxScrollExtent *
                      (start / widget.surah.ayahCount))
                  .clamp(0, _scroll.position.maxScrollExtent));
            }
          }));
    } else {
      widget.settings.setLast(widget.surah.number, 1);
    }
  }

  Future<void> _playAyah(int i) async {
    if (i < 0 || i >= _ayahs.length) return;
    setState(() {
      _playing = i;
      _surahMode = false;
      _busy = true;
    });
    widget.settings.setLast(widget.surah.number, _ayahs[i].numberInSurah);
    try {
      await _player.setUrl(
          'https://cdn.islamic.network/quran/audio/128/ar.alafasy/${_ayahs[i].globalNumber}.mp3');
      _player.play();
    } catch (_) {
      _snack('تعذر تشغيل الصوت، تأكد من الاتصال بالإنترنت');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _next() {
    if (_playing + 1 < _ayahs.length) {
      _playAyah(_playing + 1);
    } else if (mounted) {
      setState(() => _playing = -1);
    }
  }

  Future<void> _playSurah() async {
    setState(() {
      _surahMode = true;
      _playing = -1;
      _busy = true;
    });
    try {
      await _player.setUrl(
          'https://cdn.islamic.network/quran/audio-surah/128/ar.alafasy/${widget.surah.number}.mp3');
      _player.play();
    } catch (_) {
      _snack('تعذر تشغيل الصوت، تأكد من الاتصال بالإنترنت');
    }
    if (mounted) setState(() => _busy = false);
  }

  void _snack(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  @override
  void dispose() {
    _player.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    // Scale the Quran text a little on large screens.
    final scale = width >= 1200 ? 1.25 : (width >= 700 ? 1.1 : 1.0);
    final arabicStyle = GoogleFonts.amiriQuran(
      fontSize: s.fontSize * scale,
      height: 2.0,
      color: theme.colorScheme.onSurface,
    );
    final playing = _player.playing;

    return Column(
      children: [
        _Toolbar(
          settings: s,
          playing: playing && _surahMode,
          busy: _busy && _surahMode,
          onPlaySurah: () {
            if (_surahMode && playing) {
              _player.pause();
            } else if (_surahMode) {
              _player.play();
            } else {
              _playSurah();
            }
          },
        ),
        Expanded(
          child: FutureBuilder<List<Ayah>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('تعذر التحميل، تأكد من الاتصال بالإنترنت'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => setState(_load),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }
              final ayahs = snap.data!;
              final showBism = widget.surah.number != 1 &&
                  widget.surah.number != 9;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: ayahs.length + (showBism ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (showBism && index == 0) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                            textAlign: TextAlign.center,
                            style: arabicStyle.copyWith(
                                color: theme.colorScheme.primary),
                          ),
                        );
                      }
                      final i = index - (showBism ? 1 : 0);
                      return _AyahCard(
                        ayah: ayahs[i],
                        style: arabicStyle,
                        active: i == _playing,
                        showTranslation: s.showTranslation,
                        bookmarked: s.isBookmarked(
                            widget.surah.number, ayahs[i].numberInSurah),
                        onPlay: () => (i == _playing && playing)
                            ? _player.pause()
                            : _playAyah(i),
                        isPlaying: i == _playing && playing,
                        onBookmark: () => s.toggleBookmark(
                            widget.surah.number, ayahs[i].numberInSurah),
                        onTap: () => s.setLast(
                            widget.surah.number, ayahs[i].numberInSurah),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.settings,
    required this.playing,
    required this.busy,
    required this.onPlaySurah,
  });
  final Settings settings;
  final bool playing;
  final bool busy;
  final VoidCallback onPlaySurah;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: busy ? null : onPlaySurah,
              icon: Icon(playing ? Icons.pause : Icons.play_arrow),
              label: Text(playing ? 'إيقاف مؤقت' : 'استماع للسورة'),
            ),
            IconButton(
              tooltip: 'تصغير الخط',
              icon: const Icon(Icons.text_decrease),
              onPressed: () => settings.setFontSize(settings.fontSize - 2),
            ),
            IconButton(
              tooltip: 'تكبير الخط',
              icon: const Icon(Icons.text_increase),
              onPressed: () => settings.setFontSize(settings.fontSize + 2),
            ),
            FilterChip(
              label: const Text('الترجمة'),
              selected: settings.showTranslation,
              onSelected: (_) => settings.toggleTranslation(),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.ayah,
    required this.style,
    required this.active,
    required this.showTranslation,
    required this.bookmarked,
    required this.isPlaying,
    required this.onPlay,
    required this.onBookmark,
    required this.onTap,
  });

  final Ayah ayah;
  final TextStyle style;
  final bool active;
  final bool showTranslation;
  final bool bookmarked;
  final bool isPlaying;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: active ? cs.primary : cs.outlineVariant,
            width: active ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ayah.text} \u06DD${_arabicDigits(ayah.numberInSurah)}',
                style: style,
              ),
              if (showTranslation && ayah.translation != null) ...[
                const SizedBox(height: 6),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(ayah.translation!,
                        style: TextStyle(color: cs.onSurfaceVariant)),
                  ),
                ),
              ],
              Row(
                children: [
                  IconButton(
                    tooltip: 'استماع',
                    icon: Icon(isPlaying
                        ? Icons.pause_circle
                        : Icons.play_circle_outline),
                    onPressed: onPlay,
                  ),
                  IconButton(
                    tooltip: 'علامة',
                    icon: Icon(
                        bookmarked ? Icons.bookmark : Icons.bookmark_border),
                    onPressed: onBookmark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _arabicDigits(int n) {
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return n.toString().split('').map((c) => d[int.parse(c)]).join();
  }
}

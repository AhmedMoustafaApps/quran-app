import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/constants.dart';
import '../cubits/audio/audio_cubit.dart';
import '../cubits/audio/audio_state.dart';
import '../cubits/reader/reader_cubit.dart';
import '../cubits/reader/reader_state.dart';
import '../cubits/settings/settings_cubit.dart';
import '../cubits/surahs/surahs_state.dart';
import '../data/models/ayah.dart';
import '../data/models/surah.dart';
import '../data/quran_repository.dart';
import 'widgets/ayah_card.dart';
import 'widgets/failure_view.dart';
import 'widgets/reader_toolbar.dart';

class ReaderView extends StatelessWidget {
  const ReaderView({super.key, required this.surah, this.startAyah});

  final Surah surah;
  final int? startAyah;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              ReaderCubit(context.read<QuranRepository>(), surah.number)
                ..load(),
        ),
        BlocProvider(create: (_) => AudioCubit()),
      ],
      child: _ReaderBody(surah: surah, startAyah: startAyah),
    );
  }
}

class _ReaderBody extends StatefulWidget {
  const _ReaderBody({required this.surah, this.startAyah});

  final Surah surah;
  final int? startAyah;

  @override
  State<_ReaderBody> createState() => _ReaderBodyState();
}

class _ReaderBodyState extends State<_ReaderBody> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.startAyah == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<SettingsCubit>().saveProgress(widget.surah.number, 1);
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onLoaded(List<Ayah> ayahs) {
    context.read<AudioCubit>().attach(ayahs);
    final start = widget.startAyah;
    if (start == null || start <= 1) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final max = _scroll.position.maxScrollExtent;
      _scroll.jumpTo((max * start / widget.surah.ayahCount).clamp(0, max));
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ReaderCubit, ReaderState>(
          listenWhen: (a, b) => b.status == LoadStatus.success,
          listener: (context, state) => _onLoaded(state.ayahs),
        ),
        BlocListener<AudioCubit, AudioState>(
          listenWhen: (a, b) => a.errorCount != b.errorCount,
          listener: (context, state) =>
              ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تعذر تشغيل الصوت، تأكد من الاتصال بالإنترنت'),
            ),
          ),
        ),
        BlocListener<AudioCubit, AudioState>(
          listenWhen: (a, b) => a.ayahIndex != b.ayahIndex && b.ayahIndex >= 0,
          listener: (context, state) => _followAyah(state.ayahIndex),
        ),
      ],
      child: Column(
        children: [
          ReaderToolbar(surahNumber: widget.surah.number),
          Expanded(child: _AyahList(surah: widget.surah, controller: _scroll)),
        ],
      ),
    );
  }

  void _followAyah(int index) {
    final ayahs = context.read<ReaderCubit>().state.ayahs;
    if (index >= ayahs.length) return;
    final target = GlobalObjectKey(ayahs[index]).currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.4,
        duration: const Duration(milliseconds: 300),
      );
    }
  }
}

class _AyahList extends StatelessWidget {
  const _AyahList({required this.surah, required this.controller});

  final Surah surah;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReaderCubit, ReaderState>(
      builder: (context, state) {
        switch (state.status) {
          case LoadStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case LoadStatus.failure:
            return FailureView(onRetry: context.read<ReaderCubit>().load);
          case LoadStatus.success:
            return _AyahListView(
              surah: surah,
              ayahs: state.ayahs,
              controller: controller,
            );
        }
      },
    );
  }
}

class _AyahListView extends StatelessWidget {
  const _AyahListView({
    required this.surah,
    required this.ayahs,
    required this.controller,
  });

  final Surah surah;
  final List<Ayah> ayahs;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final fontSize = context.select<SettingsCubit, double>(
      (c) => c.state.fontSize,
    );
    final width = MediaQuery.sizeOf(context).width;
    final scale = width >= 1200 ? 1.25 : (width >= 700 ? 1.1 : 1.0);
    final style = GoogleFonts.amiriQuran(
      fontSize: fontSize * scale,
      height: 2.0,
      color: Theme.of(context).colorScheme.onSurface,
    );
    final showBismillah = surah.number != 1 && surah.number != 9;
    final offset = showBismillah ? 1 : 0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: readerMaxWidth),
        child: ListView.builder(
          controller: controller,
          padding: const EdgeInsets.all(12),
          itemCount: ayahs.length + offset,
          itemBuilder: (context, position) {
            if (showBismillah && position == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  bismillah,
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            }
            final index = position - offset;
            return KeyedSubtree(
              key: GlobalObjectKey(ayahs[index]),
              child: AyahCard(
                surahNumber: surah.number,
                index: index,
                ayah: ayahs[index],
                textStyle: style,
              ),
            );
          },
        ),
      ),
    );
  }
}

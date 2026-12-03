import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/constants.dart';
import '../cubits/selection/selection_cubit.dart';
import '../cubits/settings/settings_cubit.dart';
import '../cubits/settings/settings_state.dart';
import '../data/models/surah.dart';
import 'reader_view.dart';
import 'surah_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideBreakpoint;
        return BlocBuilder<SelectionCubit, SelectionState>(
          builder: (context, selection) {
            return Scaffold(
              appBar: AppBar(
                title: Text(
                  wide && selection.surah != null
                      ? 'القرآن الكريم - ${selection.surah!.name}'
                      : 'القرآن الكريم',
                ),
                actions: const [ThemeToggle()],
              ),
              body: wide
                  ? _WideLayout(selection: selection)
                  : SurahList(
                      selected: null,
                      onOpen: (surah, {ayah}) =>
                          _openPage(context, surah, ayah),
                    ),
            );
          },
        );
      },
    );
  }

  void _openPage(BuildContext context, Surah surah, int? ayah) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(surah.name)),
          body: ReaderView(surah: surah, startAyah: ayah),
        ),
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.selection});

  final SelectionState selection;

  @override
  Widget build(BuildContext context) {
    final surah = selection.surah;
    return Row(
      children: [
        SizedBox(
          width: listPaneWidth,
          child: SurahList(
            selected: surah,
            onOpen: (s, {ayah}) =>
                context.read<SelectionCubit>().select(s, ayah: ayah),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: surah == null
              ? const Center(child: Text('اختر سورة للقراءة'))
              : ReaderView(
                  key: ValueKey(surah.number),
                  surah: surah,
                  startAyah: selection.startAyah,
                ),
        ),
      ],
    );
  }
}

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SettingsCubit, SettingsState, bool>(
      selector: (state) => state.dark,
      builder: (context, dark) => IconButton(
        tooltip: 'الوضع الليلي',
        icon: Icon(dark ? Icons.light_mode : Icons.dark_mode),
        onPressed: context.read<SettingsCubit>().toggleDark,
      ),
    );
  }
}

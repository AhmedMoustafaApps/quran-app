import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/surahs/surahs_cubit.dart';
import '../cubits/surahs/surahs_state.dart';
import '../data/models/surah.dart';
import 'widgets/failure_view.dart';
import 'widgets/resume_card.dart';
import 'widgets/surah_tile.dart';

class SurahList extends StatelessWidget {
  const SurahList({super.key, required this.selected, required this.onOpen});

  final Surah? selected;
  final void Function(Surah surah, {int? ayah}) onOpen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SurahsCubit, SurahsState>(
      builder: (context, state) {
        switch (state.status) {
          case LoadStatus.loading:
            return const Center(child: CircularProgressIndicator());
          case LoadStatus.failure:
            return FailureView(onRetry: context.read<SurahsCubit>().load);
          case LoadStatus.success:
            final visible = state.visible;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    onChanged: context.read<SurahsCubit>().search,
                    decoration: InputDecoration(
                      hintText: 'ابحث عن سورة (بالاسم أو الرقم)',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                ResumeCard(
                  onOpen: (surah, ayah) => onOpen(surah, ayah: ayah),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final surah = visible[index];
                      return SurahTile(
                        surah: surah,
                        selected: selected?.number == surah.number,
                        onTap: () => onOpen(surah),
                      );
                    },
                  ),
                ),
              ],
            );
        }
      },
    );
  }
}

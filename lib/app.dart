import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme.dart';
import 'cubits/selection/selection_cubit.dart';
import 'cubits/settings/settings_cubit.dart';
import 'cubits/settings/settings_state.dart';
import 'cubits/surahs/surahs_cubit.dart';
import 'data/quran_repository.dart';
import 'ui/home_page.dart';

class QuranApp extends StatelessWidget {
  const QuranApp({super.key, required this.prefs, required this.repository});

  final SharedPreferences prefs;
  final QuranRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => SettingsCubit(prefs)),
          BlocProvider(create: (_) => SurahsCubit(repository)..load()),
          BlocProvider(create: (_) => SelectionCubit()),
        ],
        child: BlocSelector<SettingsCubit, SettingsState, bool>(
          selector: (state) => state.dark,
          builder: (context, dark) => MaterialApp(
            title: 'القرآن الكريم',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            home: const HomePage(),
          ),
        ),
      ),
    );
  }
}

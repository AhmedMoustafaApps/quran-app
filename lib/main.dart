import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'reader.dart';

final debugErrors = ValueNotifier<String>('');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (d) {
    debugErrors.value = '${debugErrors.value}\n---\n${d.exceptionAsString()}\n${d.stack.toString().split('\n').take(6).join('\n')}';
  };
  ErrorWidget.builder = (details) => Material(
        child: SingleChildScrollView(
          child: SelectableText(details.exceptionAsString(),
              textDirection: TextDirection.ltr),
        ),
      );
  final prefs = await SharedPreferences.getInstance();
  runApp(QuranApp(repo: QuranRepo(prefs), settings: Settings(prefs)));
}

class QuranApp extends StatelessWidget {
  const QuranApp({super.key, required this.repo, required this.settings});
  final QuranRepo repo;
  final Settings settings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MaterialApp(
        title: 'القرآن الكريم',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => Stack(children: [
          child!,
          ValueListenableBuilder<String>(
            valueListenable: debugErrors,
            builder: (_, v, __) => v.isEmpty
                ? const SizedBox.shrink()
                : Positioned(
                    left: 0, right: 0, bottom: 0, height: 300,
                    child: Material(
                      color: Colors.yellow,
                      child: SingleChildScrollView(
                        child: SelectableText(v,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(fontSize: 11, color: Colors.black)),
                      ),
                    ),
                  ),
          ),
        ]),
        themeMode: settings.dark ? ThemeMode.dark : ThemeMode.light,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF0F766E),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xFF0F766E),
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: HomePage(repo: repo, settings: settings),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.repo, required this.settings});
  final QuranRepo repo;
  final Settings settings;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _wideBreakpoint = 900.0;
  late Future<List<Surah>> _surahs = widget.repo.surahs();
  String _query = '';
  Surah? _selected; // used in wide layout
  int? _startAyah;

  List<Surah> _filter(List<Surah> all) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((s) =>
            s.number.toString() == q ||
            s.name.contains(q) ||
            s.englishName.toLowerCase().contains(q) ||
            s.englishTranslation.toLowerCase().contains(q))
        .toList();
  }

  void _open(Surah s, {int? ayah, required bool wide}) {
    if (wide) {
      setState(() {
        _selected = s;
        _startAyah = ayah;
      });
    } else {
      Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(s.name)),
          body: ReaderView(
            surah: s,
            repo: widget.repo,
            settings: widget.settings,
            startAyah: ayah,
          ),
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= _wideBreakpoint;
      return Scaffold(
        appBar: AppBar(
          title: Text(wide && _selected != null
              ? 'القرآن الكريم - ${_selected!.name}'
              : 'القرآن الكريم'),
          actions: [
            IconButton(
              tooltip: 'الوضع الليلي',
              icon: Icon(widget.settings.dark
                  ? Icons.light_mode
                  : Icons.dark_mode),
              onPressed: widget.settings.toggleDark,
            ),
          ],
        ),
        body: FutureBuilder<List<Surah>>(
          future: _surahs,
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
                      onPressed: () =>
                          setState(() => _surahs = widget.repo.surahs()),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }
            final all = snap.data!;
            final list = _SurahList(
              surahs: _filter(all),
              all: all,
              settings: widget.settings,
              selected: wide ? _selected : null,
              onQuery: (q) => setState(() => _query = q),
              onOpen: (s, {int? ayah}) => _open(s, ayah: ayah, wide: wide),
            );
            if (!wide) return list;
            return Row(
              children: [
                SizedBox(width: 380, child: list),
                const VerticalDivider(width: 1),
                Expanded(
                  child: _selected == null
                      ? const Center(child: Text('اختر سورة للقراءة'))
                      : ReaderView(
                          key: ValueKey(_selected!.number),
                          surah: _selected!,
                          repo: widget.repo,
                          settings: widget.settings,
                          startAyah: _startAyah,
                        ),
                ),
              ],
            );
          },
        ),
      );
    });
  }
}

class _SurahList extends StatelessWidget {
  const _SurahList({
    required this.surahs,
    required this.all,
    required this.settings,
    required this.selected,
    required this.onQuery,
    required this.onOpen,
  });

  final List<Surah> surahs;
  final List<Surah> all;
  final Settings settings;
  final Surah? selected;
  final ValueChanged<String> onQuery;
  final void Function(Surah, {int? ayah}) onOpen;

  @override
  Widget build(BuildContext context) {
    final last = settings.lastSurah;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: onQuery,
            decoration: InputDecoration(
              hintText: 'ابحث عن سورة (بالاسم أو الرقم)',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        if (last != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.history),
                title: Text(
                    'متابعة القراءة: ${all[last - 1].shortName} - آية ${settings.lastAyah}'),
                onTap: () =>
                    onOpen(all[last - 1], ayah: settings.lastAyah),
              ),
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: surahs.length,
            itemBuilder: (context, i) {
              final s = surahs[i];
              return ListTile(
                selected: selected?.number == s.number,
                leading: CircleAvatar(child: Text('${s.number}')),
                title: Text(s.name,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600)),
                subtitle: Text(
                    '${s.englishName} - ${s.ayahCount} آية - ${s.meccan ? 'مكية' : 'مدنية'}'),
                onTap: () => onOpen(s),
              );
            },
          ),
        ),
      ],
    );
  }
}

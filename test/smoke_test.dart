import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data.dart';
import 'package:quran_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('list renders wide and narrow', (tester) async {
    SharedPreferences.setMockInitialValues({
      'surahs': jsonEncode([
        {'number': 1, 'name': 'سُورَةُ ٱلْفَاتِحَةِ', 'englishName': 'Al-Faatiha', 'englishNameTranslation': 'The Opening', 'numberOfAyahs': 7, 'revelationType': 'Meccan'},
      ]),
    });
    final prefs = await SharedPreferences.getInstance();
    for (final size in [const Size(1280, 720), const Size(400, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(QuranApp(repo: QuranRepo(prefs), settings: Settings(prefs)));
      await tester.pumpAndSettle();
      expect(find.text('سُورَةُ ٱلْفَاتِحَةِ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

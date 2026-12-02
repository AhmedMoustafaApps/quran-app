import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:quran_app/app.dart';
import 'package:quran_app/data/quran_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'surahs_fixture.dart';

void main() {
  testWidgets('surah list renders on wide and narrow screens', (tester) async {
    SharedPreferences.setMockInitialValues({'surahs': surahsJson});
    final prefs = await SharedPreferences.getInstance();
    final repository = QuranRepository(
      prefs,
      MockClient((_) async => throw StateError('network')),
    );

    for (final size in const [Size(1280, 720), Size(400, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(QuranApp(prefs: prefs, repository: repository));
      await tester.pumpAndSettle();
      expect(find.text('سُورَةُ ٱلْفَاتِحَةِ'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}

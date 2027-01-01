import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:matigsalug_dictionary/app_settings.dart';
import 'package:matigsalug_dictionary/dictionary.dart';
import 'package:matigsalug_dictionary/main.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  final data = parseDictionary(
    File('test/fixtures/dictionary.json').readAsStringSync(),
  );
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );
  tearDown(() => SharedPreferencesAsyncPlatform.instance = null);

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    final settings = await AppSettings.load();
    await tester.pumpWidget(
      DictionaryApp(loader: () async => data, settings: settings),
    );
    await tester.pumpAndSettle();
  }

  ThemeMode? themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

  testWidgets('theme and linguistic choices survive a restart', (tester) async {
    await launch(tester);
    expect(themeMode(tester), ThemeMode.system);
    await tester.tap(find.byTooltip('Switch light or dark theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Dictionary options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Linguistic details'));
    await tester.pumpAndSettle();

    await launch(tester);
    expect(themeMode(tester), ThemeMode.dark);
    await tester.tap(find.byTooltip('Dictionary options'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CheckedPopupMenuItem<String>>(
            find.byType(CheckedPopupMenuItem<String>),
          )
          .checked,
      isTrue,
    );
  });

  testWidgets('switching back to the device brightness follows the device', (
    tester,
  ) async {
    await launch(tester);
    for (final expected in [ThemeMode.dark, ThemeMode.system]) {
      await tester.tap(find.byTooltip('Switch light or dark theme'));
      await tester.pumpAndSettle();
      expect(themeMode(tester), expected);
    }
    await launch(tester);
    expect(themeMode(tester), ThemeMode.system);
  });

  test('unavailable or unrecognised storage falls back to defaults', () async {
    SharedPreferencesAsyncPlatform.instance = null;
    expect((await AppSettings.load()).themeMode, ThemeMode.system);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'themeMode': 'sepia'});
    expect((await AppSettings.load()).themeMode, ThemeMode.system);
  });
}

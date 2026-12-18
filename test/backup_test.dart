/// The backup text: what an uninstall takes away, and what one paste brings
/// back. It carries the reading state only, and it refuses a text that is not
/// one of ours rather than half-applying it.
library;

import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/settings_screen.dart';
import 'package:dostor/store.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a backup carries the reading state and restores it after the app is wiped', () async {
    final MemoryStore first = MemoryStore(<String, String>{
      'saved': 'constitution:20|constitution:27',
      'progress.constitution': '19',
      'appearance': 'sepia',
      'textStep': '2',
      'lineStep': '1',
    });
    final AppState before = AppState(first);
    await before.load();
    final String text = await before.exportBackup();

    // A fresh install: nothing stored, then the text is pasted back.
    final MemoryStore second = MemoryStore();
    final AppState after = AppState(second);
    await after.load();
    expect(after.savedArticles, isEmpty);

    final int? restored = await after.importBackup(text);
    expect(restored, isNotNull);
    expect(restored!, greaterThanOrEqualTo(5));
    expect(after.savedArticles.map((Article a) => a.number).toList(), <String>['20', '27']);
    expect(after.continueReading(after.library.byId('constitution'))?.number, '19');
    expect(after.appearance.name, 'sepia');
    expect(after.textStep, 2);
    expect(after.lineStep, 1);
  });

  test('the backup text holds the reading state and nothing else', () async {
    final MemoryStore store = MemoryStore(<String, String>{
      'saved': 'constitution:20',
      'somethingElse': 'not ours',
      'appearance': 'dark',
    });
    final AppState state = AppState(store);
    await state.load();
    final String text = await state.exportBackup();
    // The stored bookmark is exported in its current shape, which load() has
    // already migrated from the old number-only key.
    expect(text.contains('constitution#'), isTrue);
    expect(text.contains('appearance'), isTrue);
    expect(text.contains('somethingElse'), isFalse, reason: 'only the keys the app owns');
    expect(text.contains('"app": "dostor"'), isTrue);
  });

  test('a text that is not a backup is refused, not half-applied', () async {
    final MemoryStore store = MemoryStore(<String, String>{'saved': 'constitution:20'});
    final AppState state = AppState(store);
    await state.load();

    expect(await state.importBackup('hello'), isNull);
    expect(await state.importBackup('{"app":"other","values":{"saved":"constitution:27"}}'), isNull);
    expect(await state.importBackup('{"app":"dostor","values":{}}'), isNull);
    expect(state.savedArticles.map((Article a) => a.number).toList(), <String>['20'],
        reason: 'a refused paste leaves the state alone');
  });

  test('a key the app does not own is ignored inside an otherwise valid backup', () async {
    final MemoryStore store = MemoryStore();
    final AppState state = AppState(store);
    await state.load();
    final int? restored = await state.importBackup(
      '{"app":"dostor","format":1,"values":{"saved":"constitution:35","evil":"x"}}',
    );
    expect(restored, 1);
    expect(state.savedArticles.map((Article a) => a.number).toList(), <String>['35']);
    final Map<String, String> stored = await store.readAll();
    expect(stored.containsKey('evil'), isFalse);
  });

  testWidgets('settings carries the two backup rows, and the export dialog shows the text',
      (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester, seed: <String, String>{'saved': 'constitution:20'});
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 24), size: Size(390, 844)),
        child: AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            builder: (BuildContext context, Widget? child) =>
                Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
            home: const SettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder copyRow = findText('نسخ نسخة احتياطية');
    // The card sits below the fold, so the list has to bring it in.
    await tester.scrollUntilVisible(copyRow, 240, scrollable: find.byType(Scrollable).first);
    expect(copyRow, findsOneWidget);
    expect(findText('استعادة نسخة'), findsOneWidget);

    await tester.ensureVisible(copyRow);
    await tester.tap(copyRow);
    await tester.pumpAndSettle();
    expect(find.text('نسخ'), findsOneWidget, reason: 'the dialog offers to copy the text');
    expect(find.textContaining('"app": "dostor"'), findsOneWidget,
        reason: 'the exported text is shown, not just promised');
  });
}

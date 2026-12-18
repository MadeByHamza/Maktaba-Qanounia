/// Bookmarks are keyed on where an article sits and on its own words, not on
/// its number. These tests move the article underneath a saved entry, in each
/// of the three ways a shipped text can change, and check that the bookmark
/// still lands on the same article.
library;

import 'dart:convert';
import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/store.dart';
import 'package:flutter_test/flutter_test.dart';


Map<String, dynamic> _constitution() =>
    jsonDecode(File('assets/data/constitution.json').readAsStringSync()) as Map<String, dynamic>;

Library _libraryOf(Map<String, dynamic> raw) =>
    Library(<LibraryDocument>[Library.parseDocument(raw, cover: null)]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a bookmark saved by the old build is found and rewritten under the new key', () async {
    final MemoryStore store = MemoryStore(<String, String>{
      'saved': 'constitution:20|constitution:27|constitution:35',
    });
    final AppState state = AppState(store);
    await state.load();

    expect(state.savedArticles.map((Article a) => a.number).toList(), <String>['20', '27', '35'],
        reason: 'the three he already has must all come back');

    final Map<String, String> after = await store.readAll();
    expect(after['saved']!.contains('constitution#'), isTrue,
        reason: 'the stored entry is upgraded, not left in the old shape');
    expect(after['saved']!.contains('constitution:20'), isFalse);
  });

  test('a bookmark survives the article being renumbered', () {
    final Map<String, dynamic> raw = _constitution();
    final Library before = _libraryOf(raw);
    final Article original = before.documents.first.articles.firstWhere((Article a) => a.number == '20');
    final String key = original.stableKey;

    final Map<String, dynamic> renumbered = _constitution();
    ((renumbered['articles'] as List<dynamic>)[original.index] as Map<String, dynamic>)['number'] = '20-1';
    final Article? found = resolveSavedEntry(_libraryOf(renumbered), key);

    expect(found, isNotNull);
    expect(found!.number, '20-1', reason: 'the same article, under the number the new extract gives it');
    expect(found.text, original.text);
  });

  test('a bookmark survives an article being inserted above it', () {
    final Map<String, dynamic> raw = _constitution();
    final Library before = _libraryOf(raw);
    final Article original = before.documents.first.articles.firstWhere((Article a) => a.number == '20');
    final String key = original.stableKey;

    final Map<String, dynamic> inserted = _constitution();
    final List<dynamic> arts = inserted['articles'] as List<dynamic>;
    arts.insert(0, <String, dynamic>{
      'number': '0',
      'text': 'مادة مدرجة للاختبار في أول النص.',
      'chapter_path': const <String>[],
    });
    final Library after = _libraryOf(inserted);
    expect(after.documents.first.articles[original.index + 1].number, '20',
        reason: 'the row really did move');
    final Article? found = resolveSavedEntry(after, key);
    expect(found, isNotNull);
    expect(found!.number, '20', reason: 'found by its own words, not by its old row');
  });

  test('a bookmark survives the body being corrected in place', () {
    final Map<String, dynamic> raw = _constitution();
    final Library before = _libraryOf(raw);
    final Article original = before.documents.first.articles.firstWhere((Article a) => a.number == '20');
    final String key = original.stableKey;

    final Map<String, dynamic> corrected = _constitution();
    ((corrected['articles'] as List<dynamic>)[original.index] as Map<String, dynamic>)['text'] =
        '${original.text} (كلمة مصححة)';
    final Article? found = resolveSavedEntry(_libraryOf(corrected), key);
    expect(found, isNotNull);
    expect(found!.number, '20', reason: 'the words changed, the article did not');
  });

  test('the reading position survives a renumbering and is rewritten in the stable shape', () async {
    final MemoryStore store = MemoryStore(<String, String>{'progress.constitution': '20'});
    final AppState state = AppState(store);
    await state.load();
    final LibraryDocument doc = state.library.byId('constitution');
    expect(state.continueReading(doc)?.number, '20', reason: 'the resume point is not lost');
    final Map<String, String> after = await store.readAll();
    expect(after['progress.constitution']!.contains('#'), isTrue,
        reason: 'the stored position is upgraded to place, words and number');

    // Move the article underneath it: same words, new number, same row.
    final Map<String, dynamic> renumbered = _constitution();
    ((renumbered['articles'] as List<dynamic>)[19] as Map<String, dynamic>)['number'] = '20-1';
    final Library after2 = _libraryOf(renumbered);
    final String entry = after['progress.constitution']!;
    final Article? found = resolveSavedEntry(after2, 'constitution#$entry');
    expect(found?.number, '20-1', reason: 'the resume point follows the article, not the number');
  });

  test('a bookmark into a text that no longer ships resolves to nothing', () {
    final Library library = _libraryOf(_constitution());
    expect(resolveSavedEntry(library, 'civil_procedure_1974#0@deadbeef#1'), isNull);
  });
}

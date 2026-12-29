/// Application state: the loaded library, reading progress, bookmarks.
library;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'chrome.dart';
import 'library.dart';
import 'models.dart';
import 'store.dart';

/// The three appearances the app draws in. The appearance covers the whole app,
/// not only the reading page: the chrome of every screen is resolved from
/// AppChrome, and the emerald stays as the accent rather than the ground in
/// sepia and dark.
enum ReadingAppearance { light, sepia, dark }

class AppState extends ChangeNotifier {
  /// [stored] is what the platform store already held when the app started.
  /// Passing it lets the saved appearance be in place before the first frame,
  /// so the app never opens light and then turns dark.
  AppState(this._store, {Map<String, String>? stored}) {
    _stored = stored;
    _welcomeSeen = stored?['welcome'] == '1';
    _applyAppearance(stored?['appearance']);
  }

  final KeyValueStore _store;
  Map<String, String>? _stored;

  void _applyAppearance(String? name) {
    if (name == null) return;
    for (final ReadingAppearance a in ReadingAppearance.values) {
      if (a.name == name) {
        _appearance = a;
        AppChrome.current = AppChrome.of(a.name);
        return;
      }
    }
  }

  /// The opening screen shows until he taps ابدأ التصفح, then never again.
  /// The flag is written to the store on that tap, so a second launch goes
  /// straight to the library, and a reinstall or cleared data starts fresh
  /// because the store goes with it.
  bool _welcomeSeen = false;
  bool get showWelcome => !_welcomeSeen;

  Future<void> dismissWelcome() async {
    if (_welcomeSeen) return;
    _welcomeSeen = true;
    notifyListeners();
    await _store.put('welcome', '1');
  }

  Library? _library;
  Library get library => _library!;
  bool get ready => _library != null;

  /// Why the library could not be read, when it could not be read at all.
  /// Null while loading and once it has loaded.
  String? _loadError;
  String? get loadError => _loadError;

  /// Try the load again after a failure, from the screen that reports it.
  Future<void> retryLoad() async {
    _loadError = null;
    notifyListeners();
    await load();
  }

  String _currentDocId = 'constitution';
  String get currentDocId => _currentDocId;
  LibraryDocument get currentDoc => library.byId(_currentDocId);

  ReadingAppearance _appearance = ReadingAppearance.light;
  ReadingAppearance get appearance => _appearance;

  /// Multiplier on the article body size. The five stops the sheet's slider
  /// offers, from smallest to largest.
  static const List<double> textSteps = <double>[0.85, 1.0, 1.15, 1.3, 1.45];
  int _textStep = 1;
  int get textStep => _textStep;
  double get textScale => textSteps[_textStep];

  void setAppearance(ReadingAppearance value) {
    if (_appearance == value) return;
    _appearance = value;
    AppChrome.current = AppChrome.of(value.name);
    _store.put('appearance', value.name);
    notifyListeners();
  }

  /// Light, sepia, dark, and back to light. One tap, wherever the button is.
  ReadingAppearance get nextAppearance {
    final List<ReadingAppearance> all = ReadingAppearance.values;
    return all[(all.indexOf(_appearance) + 1) % all.length];
  }

  void cycleAppearance() => setAppearance(nextAppearance);

  /// Line spacing on the article body: tight, normal, wide. Remembered like
  /// the text size, and applied to the law text only, never to the interface.
  static const List<double> lineSteps = <double>[1.65, 2.0, 2.4];
  static const List<String> lineNames = <String>['مضغوط', 'عادي', 'واسع'];
  int _lineStep = 1;
  int get lineStep => _lineStep;
  double get lineHeight => lineSteps[_lineStep];

  void setLineStep(int value) {
    final int next = value.clamp(0, lineSteps.length - 1);
    if (next == _lineStep) return;
    _lineStep = next;
    _store.put('lineStep', '$next');
    notifyListeners();
  }

  void setTextStep(int value) {
    final int next = value.clamp(0, textSteps.length - 1);
    if (next == _textStep) return;
    _textStep = next;
    _store.put('textStep', '$next');
    notifyListeners();
  }

  /// docId -> article number last read.
  final Map<String, String> _progress = <String, String>{};

  /// The texts opened most recently, newest first. الرئيسية's «آخر ما فتحت»
  /// reads this, so the heading is true rather than a fixed list of six.
  final List<String> _recent = <String>[];
  List<String> get recentDocIds => List<String>.unmodifiable(_recent);

  void _noteOpened(String docId) {
    _recent.remove(docId);
    _recent.insert(0, docId);
    if (_recent.length > 8) _recent.removeLast();
    _store.put('recent', _recent.join('|'));
  }

  /// Saved article keys, in the order they were saved.
  final List<String> _saved = <String>[];

  Future<void> load() async {
    // A missing or unreadable asset must land here, not as an unhandled error
    // that leaves the shell on its empty ground forever.
    try {
      _library = await Library.load();
    } catch (error) {
      _loadError = error.toString();
      notifyListeners();
      return;
    }
    final Map<String, String> stored = _stored ?? await _store.readAll();
    _stored = null;
    _welcomeSeen = stored['welcome'] == '1';
    final String? doc = stored['currentDoc'];
    if (doc != null && _library!.documents.any((LibraryDocument d) => d.id == doc)) {
      _currentDocId = doc;
    }
    stored.forEach((String key, String value) {
      if (!key.startsWith('progress.')) return;
      final String docId = key.substring(9);
      // A position stored by an older build is a bare article number. Resolve
      // it now and write it back in the stable shape, so the resume point
      // survives the next renumbering instead of pointing at nothing.
      if (value.contains('#')) {
        _progress[docId] = value;
        return;
      }
      final Article? a = resolveSavedEntry(_library!, '$docId:$value');
      if (a == null) return;
      _progress[docId] = _progressEntry(a);
      _store.put(key, _progress[docId]!);
    });
    _applyAppearance(stored['appearance']);
    final int? line = int.tryParse(stored['lineStep'] ?? '');
    if (line != null) _lineStep = line.clamp(0, lineSteps.length - 1);
    final int? step = int.tryParse(stored['textStep'] ?? '');
    if (step != null) _textStep = step.clamp(0, textSteps.length - 1);
    final String? recentList = stored['recent'];
    if (recentList != null && recentList.isNotEmpty) {
      for (final String id in recentList.split('|')) {
        if (id.isNotEmpty && _library!.documents.any((LibraryDocument d) => d.id == id) && !_recent.contains(id)) {
          _recent.add(id);
        }
      }
    }
    final String? savedList = stored['saved'];
    if (savedList != null && savedList.isNotEmpty) {
      final List<String> before = <String>[
        for (final String k in savedList.split('|'))
          if (k.isNotEmpty) k,
      ];
      for (final String key in before) {
        // Resolve every stored entry, whichever shape it was written in: an
        // entry whose text no longer ships is dropped rather than skipped on
        // every read, and an entry written under the old number-only key is
        // upgraded to the stable key so a later renumbering cannot orphan it.
        final Article? article = resolveSavedEntry(library, key);
        if (article == null) continue;
        if (!_saved.contains(article.stableKey)) _saved.add(article.stableKey);
      }
      final String rewritten = _saved.join('|');
      if (rewritten != before.join('|')) _store.put('saved', rewritten);
    }
    notifyListeners();
  }

  void setCurrentDoc(String id) {
    if (_currentDocId != id) {
      _currentDocId = id;
      _store.put('currentDoc', id);
    }
    _noteOpened(id);
    notifyListeners();
  }

  void markRead(LibraryDocument doc, Article article) {
    _noteOpened(doc.id);
    final String entry = _progressEntry(article);
    if (_progress[doc.id] == entry) return;
    _progress[doc.id] = entry;
    _store.put('progress.${doc.id}', entry);
    notifyListeners();
  }

  /// Where an article is, in the same shape a bookmark uses: place, the words
  /// it had, and the number as the last resort. The reading position is not
  /// allowed to depend on the number alone, or a corrected extract that
  /// renumbers a row would send «تابع القراءة» to a different article.
  static String _progressEntry(Article article) =>
      '${article.index}@${textFingerprint(article.text)}#${article.number}';

  /// The article the continue-reading card points at, or null when the
  /// document has not been opened yet.
  Article? continueReading(LibraryDocument doc) {
    final String? entry = _progress[doc.id];
    if (entry == null) return null;
    final String full = entry.contains('#') ? '${doc.id}#$entry' : '${doc.id}:$entry';
    return resolveSavedEntry(library, full);
  }

  bool isSaved(Article article) => _saved.contains(article.stableKey);

  void toggleSaved(Article article) {
    if (!_saved.remove(article.stableKey)) {
      _saved.add(article.stableKey);
    }
    _store.put('saved', _saved.join('|'));
    notifyListeners();
  }

  /// The values a reader would lose with the app: what the app stores about
  /// his reading, and nothing else. Used by the backup and restore rows in
  /// الإعدادات, so an uninstall can be undone by pasting one text back.
  static const List<String> backupKeys = <String>[
    'welcome',
    'currentDoc',
    'appearance',
    'lineStep',
    'textStep',
    'saved',
  ];

  static bool _isBackupKey(String key) =>
      backupKeys.contains(key) || key.startsWith('progress.');

  /// The stored reading state as one JSON text, meant to be copied and kept
  /// somewhere outside the app: a note, a message to himself.
  Future<String> exportBackup() async {
    final Map<String, String> all = await _store.readAll();
    final Map<String, String> values = <String, String>{
      for (final MapEntry<String, String> e in all.entries)
        if (_isBackupKey(e.key)) e.key: e.value,
    };
    return const JsonEncoder.withIndent('  ').convert(<String, Object>{
      'app': 'dostor',
      'format': 1,
      'values': values,
    });
  }

  /// Reads a text made by [exportBackup] and puts the reading state back.
  /// Returns how many values were restored, or null when the text is not a
  /// backup of this app. Unknown keys are ignored rather than trusted.
  Future<int?> importBackup(String text) async {
    Object? decoded;
    try {
      decoded = jsonDecode(text.trim());
    } catch (_) {
      return null;
    }
    if (decoded is! Map<String, dynamic>) return null;
    if (decoded['app'] != 'dostor') return null;
    final Object? values = decoded['values'];
    if (values is! Map<String, dynamic>) return null;

    int restored = 0;
    for (final MapEntry<String, dynamic> entry in values.entries) {
      final Object? value = entry.value;
      if (value is! String) continue;
      if (!_isBackupKey(entry.key)) continue;
      await _store.put(entry.key, value);
      restored++;
    }
    if (restored == 0) return null;
    // Read the state back through the same path a cold start uses, so the
    // screen after the paste is the screen after a relaunch.
    _progress.clear();
    _saved.clear();
    _stored = null;
    await load();
    return restored;
  }

  /// Saved articles, newest first, resolved against the library.
  List<Article> get savedArticles {
    final List<Article> out = <Article>[];
    for (final String key in _saved) {
      final Article? a = resolveSavedEntry(library, key);
      if (a != null) out.add(a);
    }
    return out;
  }

  LibraryDocument docOf(Article a) => library.byId(a.docId);
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final AppScope? scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final AppScope? scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope missing');
    return scope!.notifier!;
  }
}

/// Finds the article a stored bookmark points at, whatever has happened to
/// the text since it was saved. Tried in this order, and the first hit wins:
///  1. the same place, with the same words (nothing moved);
///  2. the same words somewhere else (an article was inserted or removed
///     above it, so its row moved but it is still the same article);
///  3. the same number (its words were corrected in place).
/// An entry written by an older build as `docId:number` is read by number.
Article? resolveSavedEntry(Library library, String entry) {
  final int hash = entry.indexOf('#');
  if (hash < 0) {
    final int sep = entry.indexOf(':');
    if (sep < 0) return null;
    final LibraryDocument? doc = _docById(library, entry.substring(0, sep));
    if (doc == null) return null;
    final String number = entry.substring(sep + 1);
    for (final Article a in doc.articles) {
      if (a.number == number) return a;
    }
    return null;
  }
  final LibraryDocument? doc = _docById(library, entry.substring(0, hash));
  if (doc == null) return null;
  final List<String> rest = entry.substring(hash + 1).split('#');
  final String head = rest.isNotEmpty ? rest[0] : '';
  final String number = rest.length > 1 ? rest[1] : '';
  final int at = head.indexOf('@');
  final int? index = at < 0 ? null : int.tryParse(head.substring(0, at));
  final String fingerprint = at < 0 ? '' : head.substring(at + 1);

  if (index != null && index >= 0 && index < doc.articles.length) {
    final Article a = doc.articles[index];
    if (fingerprint.isEmpty || textFingerprint(a.text) == fingerprint) return a;
  }
  if (fingerprint.isNotEmpty) {
    for (final Article a in doc.articles) {
      if (textFingerprint(a.text) == fingerprint) return a;
    }
  }
  if (number.isNotEmpty) {
    for (final Article a in doc.articles) {
      if (a.number == number) return a;
    }
  }
  return null;
}

LibraryDocument? _docById(Library library, String id) {
  for (final LibraryDocument d in library.documents) {
    if (d.id == id) return d;
  }
  return null;
}


/// Application state: the loaded library, reading progress, bookmarks.
library;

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

  Library? _library;
  Library get library => _library!;
  bool get ready => _library != null;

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

  /// Saved article keys, in the order they were saved.
  final List<String> _saved = <String>[];

  Future<void> load() async {
    _library = await Library.load();
    final Map<String, String> stored = _stored ?? await _store.readAll();
    _stored = null;
    final String? doc = stored['currentDoc'];
    if (doc != null && _library!.documents.any((LibraryDocument d) => d.id == doc)) {
      _currentDocId = doc;
    }
    stored.forEach((String key, String value) {
      if (key.startsWith('progress.')) _progress[key.substring(9)] = value;
    });
    _applyAppearance(stored['appearance']);
    final int? line = int.tryParse(stored['lineStep'] ?? '');
    if (line != null) _lineStep = line.clamp(0, lineSteps.length - 1);
    final int? step = int.tryParse(stored['textStep'] ?? '');
    if (step != null) _textStep = step.clamp(0, textSteps.length - 1);
    final String? savedList = stored['saved'];
    if (savedList != null && savedList.isNotEmpty) {
      for (final String key in savedList.split('|')) {
        if (key.isNotEmpty) _saved.add(key);
      }
    }
    notifyListeners();
  }

  void setCurrentDoc(String id) {
    if (_currentDocId == id) return;
    _currentDocId = id;
    _store.put('currentDoc', id);
    notifyListeners();
  }

  void markRead(LibraryDocument doc, Article article) {
    if (_progress[doc.id] == article.number) return;
    _progress[doc.id] = article.number;
    _store.put('progress.${doc.id}', article.number);
    notifyListeners();
  }

  /// The article the continue-reading card points at, or null when the
  /// document has not been opened yet.
  Article? continueReading(LibraryDocument doc) {
    final String? number = _progress[doc.id];
    if (number == null) return null;
    for (final Article a in doc.articles) {
      if (a.number == number) return a;
    }
    return null;
  }

  bool isSaved(Article article) => _saved.contains(article.key);

  void toggleSaved(Article article) {
    if (!_saved.remove(article.key)) {
      _saved.add(article.key);
    }
    _store.put('saved', _saved.join('|'));
    notifyListeners();
  }

  /// Saved articles, newest first, resolved against the library.
  List<Article> get savedArticles {
    final List<Article> out = <Article>[];
    for (final String key in _saved) {
      final int sep = key.indexOf(':');
      if (sep < 0) continue;
      final String docId = key.substring(0, sep);
      final String number = key.substring(sep + 1);
      LibraryDocument? doc;
      for (final LibraryDocument d in library.documents) {
        if (d.id == docId) {
          doc = d;
          break;
        }
      }
      if (doc == null) continue;
      for (final Article a in doc.articles) {
        if (a.number == number) {
          out.add(a);
          break;
        }
      }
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

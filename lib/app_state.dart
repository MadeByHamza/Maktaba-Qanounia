/// Application state: the loaded library, reading progress, bookmarks.
library;

import 'package:material_ui/material_ui.dart';

import 'library.dart';
import 'models.dart';
import 'store.dart';

class AppState extends ChangeNotifier {
  AppState(this._store);

  final KeyValueStore _store;

  Library? _library;
  Library get library => _library!;
  bool get ready => _library != null;

  String _currentDocId = 'constitution';
  String get currentDocId => _currentDocId;
  LibraryDocument get currentDoc => library.byId(_currentDocId);

  /// docId -> article number last read.
  final Map<String, String> _progress = <String, String>{};

  /// Saved article keys, in the order they were saved.
  final List<String> _saved = <String>[];

  Future<void> load() async {
    _library = await Library.load();
    final Map<String, String> stored = await _store.readAll();
    final String? doc = stored['currentDoc'];
    if (doc != null && _library!.documents.any((LibraryDocument d) => d.id == doc)) {
      _currentDocId = doc;
    }
    stored.forEach((String key, String value) {
      if (key.startsWith('progress.')) _progress[key.substring(9)] = value;
    });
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

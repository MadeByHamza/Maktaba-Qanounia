import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/main.dart';
import 'package:dostor/store.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<String, List<String>> _families = <String, List<String>>{
  'PlexSans': <String>[
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ],
  'Amiri': <String>[
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ],
  'ArefRuqaa': <String>[
    'assets/fonts/ArefRuqaa-Regular.ttf',
    'assets/fonts/ArefRuqaa-Bold.ttf',
  ],
};

/// Registers the bundled fonts so renders and tests use the real typefaces.
Future<void> loadAppFonts() async {
  await _loadMaterialIcons();
  for (final MapEntry<String, List<String>> family in _families.entries) {
    final FontLoader loader = FontLoader(family.key);
    for (final String path in family.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

/// The icon glyphs live in the Flutter SDK rather than the app, and widget
/// tests do not load them by default, so renders would show empty boxes.
Future<void> _loadMaterialIcons() async {
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final File file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final FontLoader loader = FontLoader('MaterialIcons');
  loader.addFont(file.readAsBytes().then((Uint8List bytes) => ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<AppState> bootState({Map<String, String> seed = const <String, String>{}}) async {
  final AppState state = AppState(MemoryStore(seed));
  await state.load();
  return state;
}

/// Loading the library reads real assets, which deadlocks inside the fake
/// async zone a widget test runs in. Run it through [WidgetTester.runAsync].
Future<AppState> bootStateIn(
  WidgetTester tester, {
  Map<String, String> seed = const <String, String>{},
}) async {
  late AppState state;
  await tester.runAsync(() async {
    state = await bootState(seed: seed);
  });
  return state;
}

Future<void> pumpApp(WidgetTester tester, AppState state,
    {int tab = 0, bool welcome = false}) async {
  // The opening screen is what a fresh install shows. Every other test is
  // about the library, so it starts past it unless it asks for it.
  if (!welcome) await state.dismissWelcome();
  await tester.pumpWidget(DostorApp(state: state, initialTab: tab));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 32));
}

/// 390x844 logical points at 2x, the size the mock-ups were drawn at.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// A minimal constitution-shaped document carrying a preamble, for the screens
/// that show التصدير before the real extract lands. It uses the extract's real
/// shape, `{title, paragraphs}`. The paragraphs are stand-in text: they exist to
/// size the page, not to be read as the constitution.
LibraryDocument docWithPreamble({
  String title = 'تصدير',
  List<String> paragraphs = const <String>[
    'إن المملكة المغربية، وفاء لاختيارها الذي لا رجعة فيه، في بناء دولة ديمقراطية يسودها الحق والقانون، تواصل بلا هوادة مسيرتها في تقوية مؤسسات دولة حديثة.',
    'المملكة المغربية دولة إسلامية ذات سيادة كاملة، متشبثة بوحدتها الوطنية والترابية، وبصيانة تلاحم وتنوع مقومات هويتها الوطنية.',
    'وإدراكا منها لضرورة تقوية الدور الذي تضطلع به على الصعيد الدولي، فإن المملكة المغربية تتعهد بالتزام ما تقتضيه مواثيقها من مبادئ وحقوق وواجبات.',
    'وتؤكد تشبثها بحقوق الإنسان كما هي متعارف عليها عالميا، كما تؤكد عزمها على مواصلة العمل للمحافظة على السلام والأمن في العالم.',
    'ويشكل هذا التصدير جزءا لا يتجزأ من هذا الدستور.',
  ],
}) {
  return Library.parseDocument(<String, dynamic>{
    'document': <String, dynamic>{
      'id': 'constitution',
      'title': 'الدستور',
      'article_term': 'الفصل',
      'instrument': 'ظهير شريف رقم 1.11.91',
      'consolidation_date': '2011-07-30',
      'source_url': 'https://example.invalid/constitution.pdf',
    },
    'preamble': <String, dynamic>{'title': title, 'paragraphs': paragraphs},
    'articles': <Map<String, dynamic>>[
      <String, dynamic>{
        'number': '1',
        'text': 'نظام الحكم بالمغرب نظام ملكية دستورية ديمقراطية برلمانية.',
        'chapter_path': <String>['الباب الأول: أحكام عامة'],
      },
      <String, dynamic>{
        'number': '2',
        'text': 'السيادة للأمة تمارسها مباشرة بالاستفتاء.',
        'chapter_path': <String>['الباب الأول: أحكام عامة'],
      },
    ],
    'chapters': <Map<String, dynamic>>[
      <String, dynamic>{
        'title': 'الباب الأول: أحكام عامة',
        'level': 1,
        'keyword': 'الباب',
        'label': 'الباب الأول',
        'name': 'أحكام عامة',
        'has_title': true,
        'children': <dynamic>[],
      },
    ],
    'diagnostics': <String, dynamic>{'articles_base': 2},
  });
}

/// A one-article document carrying a printed word, in the shape the extract
/// writes: the text holds the corrected word and `print_forms` points at it.
LibraryDocument docWithPrintForm({
  String bulletin = 'not_checked',
  String bulletinRef = '',
}) {
  const String text = 'يعتبر تمويل الإرهاب فعلا إرهابيا، ويشمل كل فعل من هذا القبيل.';
  const String corrected = 'فعلا';
  final int start = text.indexOf(corrected);
  return Library.parseDocument(<String, dynamic>{
    'document': <String, dynamic>{
      'id': 'criminal',
      'title': 'مجموعة القانون الجنائي',
      'article_term': 'الفصل',
      'instrument': 'ظهير شريف رقم 1.59.413',
      'consolidation_date': '2024-08-22',
      'source_url': 'https://example.invalid/criminal.pdf',
    },
    'articles': <Map<String, dynamic>>[
      <String, dynamic>{
        'number': '218-4',
        'text': text,
        'chapter_path': <String>['الكتاب الأول: في العقوبات والتدابير الوقائية'],
        'print_forms': <Map<String, dynamic>>[
          <String, dynamic>{
            'start': start,
            'length': corrected.length,
            'printed': 'فعال',
            'corrected': corrected,
            'page': 70,
            'bulletin': bulletin,
            'bulletin_ref': bulletinRef,
          },
        ],
      },
    ],
    'chapters': <Map<String, dynamic>>[
      <String, dynamic>{
        'title': 'الكتاب الأول: في العقوبات والتدابير الوقائية',
        'level': 1,
        'keyword': 'الكتاب',
        'label': 'الكتاب الأول',
        'name': 'في العقوبات والتدابير الوقائية',
        'has_title': true,
        'children': <dynamic>[],
      },
    ],
    'diagnostics': <String, dynamic>{'articles_base': 1},
  });
}

/// The characters a reader sees, with the directional isolates the app puts
/// around numbers removed. A test asserts what is read, not the invisible marks
/// that keep a number in order on a right-to-left line.
String readText(String s) => s.replaceAll(RegExp('[\u2066-\u2069]'), '');

String _textOf(Text t) => t.data ?? t.textSpan?.toPlainText() ?? '';

/// find.text, ignoring the isolates.
Finder findText(String s) => find.byWidgetPredicate(
      (Widget w) => w is Text && readText(_textOf(w)) == readText(s),
      description: 'text "$s"',
    );

/// find.textContaining, ignoring the isolates.
Finder findTextContaining(String s) => find.byWidgetPredicate(
      (Widget w) => w is Text && readText(_textOf(w)).contains(readText(s)),
      description: 'text containing "$s"',
    );

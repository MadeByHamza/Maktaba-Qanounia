import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// One block of a lesson page: a heading, a sub-heading or a paragraph.
class LessonBlock {
  const LessonBlock({required this.kind, required this.text});

  final String kind;
  final String text;

  static const Set<String> _headings = <String>{'head', 'sub', 'title'};

  bool get isHeading => _headings.contains(kind);
}

class LessonPage {
  const LessonPage({required this.number, required this.blocks});

  final int number;
  final List<LessonBlock> blocks;
}

/// A lesson read off its own pages, with the source it came from kept beside it.
///
/// Nothing here is invented and nothing is machine-guessed: every block is what
/// the page shows, and the page number travels with it so a reader can go back
/// to the page and check.
class LessonText {
  const LessonText({
    required this.id,
    required this.module,
    required this.semester,
    required this.title,
    required this.subtitle,
    required this.year,
    required this.teacher,
    required this.sourceName,
    required this.sourceId,
    required this.pagesRead,
    required this.pages,
  });

  final String id;
  final String module;
  final String semester;
  final String title;
  final String subtitle;
  final String year;
  final String teacher;
  final String sourceName;
  final String sourceId;
  final String pagesRead;
  final List<LessonPage> pages;

  String get sourceUrl => 'https://drive.google.com/file/d/$sourceId/view';

  static LessonText fromJson(Map<String, dynamic> json) {
    return LessonText(
      id: json['id'] as String,
      module: json['module'] as String,
      semester: json['semester'] as String,
      title: json['title'] as String,
      subtitle: (json['subtitle'] ?? '') as String,
      year: (json['year'] ?? '') as String,
      teacher: (json['teacher'] ?? '') as String,
      sourceName: json['source_name'] as String,
      sourceId: json['source_id'] as String,
      pagesRead: (json['pages_read'] ?? '') as String,
      pages: <LessonPage>[
        for (final dynamic p in json['pages'] as List<dynamic>)
          LessonPage(
            number: (p as Map<String, dynamic>)['n'] as int,
            blocks: <LessonBlock>[
              for (final dynamic b in p['blocks'] as List<dynamic>)
                LessonBlock(
                  kind: (b as Map<String, dynamic>)['k'] as String,
                  text: b['t'] as String,
                ),
            ],
          ),
      ],
    );
  }

  /// The lessons whose text has been read so far, by asset path.
  static const Map<String, String> assets = <String, String>{
    'nazariya-dusturiya-lecture-2':
        'assets/lessons/nazariya-dusturiya-lecture-2.json',
  };

  static Future<LessonText> load(String id) async {
    final String raw = await rootBundle.loadString(assets[id]!);
    return LessonText.fromJson(json.decode(raw) as Map<String, dynamic>);
  }

  static bool hasText(String id) => assets.containsKey(id);
}

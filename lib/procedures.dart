/// The administrative procedures section: what each procedure needs, where it
/// is done, what it costs and how long it takes, taken from the official pages
/// that publish it.
///
/// Nothing here is written by the app. Every string comes from the source named
/// on the procedure, and where a source states no fee or no duration the field
/// says «غير مذكور» rather than carrying a guess.
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

const String kProceduresPath = 'assets/data/procedures.json';

/// Where one procedure was read, and the page it was read from.
class ProcedureSource {
  const ProcedureSource({required this.name, required this.url});

  final String name;
  final String url;
}

/// One numbered step, exactly as the source lists it.
class ProcedureStep {
  const ProcedureStep({required this.title, required this.body});

  final String title;
  final String body;
}

class Procedure {
  const Procedure({
    required this.id,
    required this.title,
    required this.fullTitle,
    required this.category,
    required this.letter,
    required this.delayShort,
    required this.fee,
    required this.duration,
    required this.durationNote,
    required this.whereNote,
    required this.documents,
    required this.steps,
    required this.where,
    required this.delivery,
    required this.legal,
    required this.sources,
  });

  final String id;

  /// The short name on the list, e.g. «عقد الميلاد».
  final String title;

  /// The title the source publishes.
  final String fullTitle;
  final String category;
  final String letter;

  /// The delay as the list row shows it, taken from the source's own wording.
  final String delayShort;
  final String fee;
  final String duration;

  /// A second line under the duration when the source prints one.
  final String durationNote;
  final String whereNote;

  final List<String> documents;
  final List<ProcedureStep> steps;
  final List<String> where;
  final List<String> delivery;

  /// The legal texts the source names. The app shows each one and says whether
  /// it is in the library yet; it never invents the article.
  final List<String> legal;
  final List<ProcedureSource> sources;

  int get documentCount => documents.length;
  bool get hasSteps => steps.isNotEmpty;
}

/// A procedure he asked for that no official page publishes yet, with the
/// reason it is not there.
class PendingProcedure {
  const PendingProcedure({required this.title, required this.reason});

  final String title;
  final String reason;
}

class ProcedureBook {
  const ProcedureBook({
    required this.readDate,
    required this.procedures,
    required this.pending,
  });

  final String readDate;
  final List<Procedure> procedures;
  final List<PendingProcedure> pending;

  static Future<ProcedureBook> load() async {
    final String raw = await rootBundle.loadString(kProceduresPath);
    return parse(jsonDecode(raw));
  }

  static ProcedureBook parse(Object? decoded) {
    final Map<String, dynamic> json = decoded! as Map<String, dynamic>;
    final List<Procedure> procedures = <Procedure>[
      for (final Object? item in (json['procedures'] as List<Object?>? ?? const <Object?>[]))
        _procedure(item! as Map<String, dynamic>),
    ];
    final List<PendingProcedure> pending = <PendingProcedure>[
      for (final Object? item in (json['pending'] as List<Object?>? ?? const <Object?>[]))
        PendingProcedure(
          title: (item! as Map<String, dynamic>)['title'] as String? ?? '',
          reason: (item as Map<String, dynamic>)['reason'] as String? ?? '',
        ),
    ];
    return ProcedureBook(
      readDate: json['read_date'] as String? ?? '',
      procedures: procedures,
      pending: pending,
    );
  }

  static Procedure _procedure(Map<String, dynamic> json) {
    List<String> strings(String key) => <String>[
      for (final Object? v in (json[key] as List<Object?>? ?? const <Object?>[])) v as String,
    ];
    return Procedure(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      fullTitle: json['full_title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      letter: json['letter'] as String? ?? '•',
      delayShort: json['delay_short'] as String? ?? 'غير مذكور',
      fee: json['fee'] as String? ?? 'غير مذكور',
      duration: json['duration'] as String? ?? 'غير مذكور',
      durationNote: json['duration_note'] as String? ?? '',
      whereNote: json['where_note'] as String? ?? '',
      documents: strings('documents'),
      steps: <ProcedureStep>[
        for (final Object? v in (json['steps'] as List<Object?>? ?? const <Object?>[]))
          ProcedureStep(
            title: (v! as Map<String, dynamic>)['title'] as String? ?? '',
            body: (v as Map<String, dynamic>)['body'] as String? ?? '',
          ),
      ],
      where: strings('where'),
      delivery: strings('delivery'),
      legal: strings('legal'),
      sources: <ProcedureSource>[
        for (final Object? v in (json['sources'] as List<Object?>? ?? const <Object?>[]))
          ProcedureSource(
            name: (v! as Map<String, dynamic>)['name'] as String? ?? '',
            url: (v as Map<String, dynamic>)['url'] as String? ?? '',
          ),
      ],
    );
  }
}

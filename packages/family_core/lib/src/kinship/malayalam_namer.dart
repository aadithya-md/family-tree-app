import 'dart:convert';

import '../model/entities.dart';
import 'english_namer.dart';
import 'relation_path.dart';
import 'tables/ml_central.dart';

class MlTerm {
  const MlTerm(this.script, this.latin);
  final String script;
  final String latin;

  @override
  String toString() => '$script ($latin)';
}

class KinshipTable {
  KinshipTable({required this.id, required this.version, required this.name, required this.terms});

  factory KinshipTable.fromJson(Map<String, Object?> json) {
    final raw = json['terms'] as Map<String, Object?>;
    return KinshipTable(
      id: json['id'] as String,
      version: json['version'] as int,
      name: json['name'] as String,
      terms: {
        for (final e in raw.entries)
          e.key: MlTerm((e.value as List)[0] as String, (e.value as List)[1] as String),
      },
    );
  }

  static final KinshipTable mlCentral =
      KinshipTable.fromJson(jsonDecode(mlCentralTableJson) as Map<String, Object?>);

  final String id;
  final int version;
  final String name;
  final Map<String, MlTerm> terms;
}

class MlLabel {
  const MlLabel(this.term, {this.needsAgeHint = false, this.descriptive = false});
  final MlTerm term;

  /// Set when an elder/younger choice could not be made and a neutral term was used.
  final bool needsAgeHint;
  final bool descriptive;
}

/// Names a relation by matching its path against a data table. Falls back to a descriptive chain
/// (“Achante Chettante Makan”) so every person always has a label.
class MalayalamNamer {
  MalayalamNamer({KinshipTable? table}) : table = table ?? KinshipTable.mlCentral;

  final KinshipTable table;
  static const _english = EnglishNamer();

  MlLabel name(Relation r) {
    if (r.isSelf) return const MlLabel(MlTerm('ഞാൻ', 'Njan'));
    final tokens = r.steps.map(_token).toList();
    final needsAge = tokens.any((t) => t == 'B' || t == 'Z');
    final key = tokens.join('.');
    final exact = table.terms[key];
    if (exact != null) return MlLabel(exact, needsAgeHint: needsAge);

    if (r.isBlood && r.steps.every((s) => s.kind == StepKind.parent) && r.steps.length >= 3) {
      final g = r.steps.last.gender;
      final t = table.terms[g == Gender.female ? 'ancestor3:f' : 'ancestor3:m'];
      if (t != null && g != Gender.unknown && g != Gender.other) return MlLabel(t);
    }

    if (r.isBlood && r.generation == 0 && r.steps.length >= 3) {
      final g = r.steps.last.gender;
      final elder = r.targetElderThanViewer;
      if (elder != null && (g == Gender.male || g == Gender.female)) {
        final k = 'cousin:${elder ? 'e' : 'y'}${g == Gender.male ? 'B' : 'Z'}';
        final t = table.terms[k];
        if (t != null) return MlLabel(t);
      }
    }

    return MlLabel(_describe(tokens, r.steps), needsAgeHint: needsAge, descriptive: true);
  }

  MlTerm _describe(List<String> tokens, List<PathStep> steps) {
    final scripts = <String>[];
    final latins = <String>[];
    var i = 0;
    while (i < tokens.length) {
      var matched = 0;
      MlTerm? term;
      for (var j = tokens.length; j > i; j--) {
        final t = table.terms[tokens.sublist(i, j).join('.')];
        if (t != null) {
          term = t;
          matched = j - i;
          break;
        }
      }
      if (term == null) {
        final w = _english.stepWord(steps[i]);
        term = MlTerm(w, w);
        matched = 1;
      }
      final last = i + matched >= tokens.length;
      scripts.add(last ? term.script : genitiveScript(term.script));
      latins.add(last ? term.latin : genitiveLatin(term.latin));
      i += matched;
    }
    return MlTerm(scripts.join(' '), capitalize(latins.join(' ')));
  }

  String _token(PathStep s) {
    final m = s.gender == Gender.male;
    final f = s.gender == Gender.female;
    switch (s.kind) {
      case StepKind.parent:
        return m ? 'F' : (f ? 'M' : 'P');
      case StepKind.child:
        return m ? 'S' : (f ? 'D' : 'C');
      case StepKind.partner:
        return m ? 'H' : (f ? 'W' : 'Sp');
      case StepKind.sibling:
        if (!m && !f) return 'Sib';
        final base = m ? 'B' : 'Z';
        if (s.elder == null) return base;
        return '${s.elder! ? 'e' : 'y'}$base';
    }
  }
}

/// Possessive forms for descriptive chains: Achan → Achante, Amma → Ammayude.
String genitiveLatin(String w) {
  if (w.endsWith('an') || w.endsWith('en') || w.endsWith('in') || w.endsWith('on')) return '${w}te';
  if (w.endsWith('n')) return '${w}te';
  if (w.endsWith('l')) return '${w}ude';
  if (w.endsWith('u')) return '${w.substring(0, w.length - 1)}inte';
  if (w.endsWith('a') || w.endsWith('i') || w.endsWith('e')) return '${w}yude';
  return '$w’s';
}

String genitiveScript(String w) {
  if (w.endsWith('ൻ')) return '${w.substring(0, w.length - 1)}ന്റെ';
  if (w.endsWith('ൾ')) return '${w.substring(0, w.length - 1)}ളുടെ';
  if (w.endsWith('്')) return '${w.substring(0, w.length - 1)}ിന്റെ';
  final last = w.codeUnitAt(w.length - 1);
  final isMalayalam = last >= 0x0D00 && last <= 0x0D7F;
  if (isMalayalam) return '$wയുടെ';
  return '$w’s';
}

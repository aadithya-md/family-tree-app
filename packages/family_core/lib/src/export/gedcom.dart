import '../model/entities.dart';
import '../model/family_graph.dart';
import '../model/fuzzy_date.dart';

enum GedcomVersion { v7, v551 }

/// Writes GEDCOM 7.0 (or 5.5.1 for older apps). Couples and their children become FAM records,
/// adopted and step links use PEDI, and fuzzy dates map onto ABT, BEF, AFT and BET … AND.
class GedcomWriter {
  GedcomWriter(this.graph, {this.version = GedcomVersion.v7, this.hideLivingDetails = true, DateTime? now}) : now = now ?? DateTime.now();

  final FamilyGraph graph;
  final GedcomVersion version;

  /// Keeps only a living person's name and links.
  final bool hideLivingDetails;
  final DateTime now;

  static const _months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

  String write() {
    final people = graph.visiblePeople.toList()..sort((a, b) => a.id.compareTo(b.id));
    final included = people.map((p) => p.id).toSet();
    final indi = {for (var i = 0; i < people.length; i++) people[i].id: '@I${i + 1}@'};

    // A family per partnership, plus one per distinct set of parents not already covered.
    final families = <_Fam>[];
    final famByParents = <String, _Fam>{};
    String key(Iterable<String> ids) => (ids.toList()..sort()).join('|');
    for (final p in people) {
      for (final ps in graph.partnerships(p.id)) {
        final other = ps.other(p.id);
        if (!included.contains(other) || p.id.compareTo(other) > 0) continue;
        final fam = _Fam('@F${families.length + 1}@', [p.id, other], ps);
        families.add(fam);
        famByParents[key(fam.parents)] = fam;
      }
    }
    final childFam = <String, List<(_Fam, ParentType)>>{};
    for (final c in people) {
      final edges = graph.parentEdges(c.id).where((e) => included.contains(e.parentId)).toList();
      if (edges.isEmpty) continue;
      final groups = <String, List<ParentChild>>{};
      final bio = edges.where((e) => e.type == ParentType.biological).toList();
      if (bio.isNotEmpty) groups[key(bio.map((e) => e.parentId))] = bio;
      for (final e in edges.where((e) => e.type != ParentType.biological)) {
        groups[key([e.parentId])] = [e];
      }
      // A step-parent married to a birth parent shares that couple's family.
      for (final entry in groups.entries) {
        var fam = famByParents[entry.key];
        if (fam == null && entry.value.length == 1) {
          final pid = entry.value.first.parentId;
          for (final ps in graph.partnerships(pid)) {
            final f = famByParents[key([pid, ps.other(pid)])];
            if (f != null && bio.any((b) => b.parentId == ps.other(pid))) fam = f;
          }
        }
        if (fam == null) {
          fam = _Fam('@F${families.length + 1}@', entry.value.map((e) => e.parentId).toList(), null);
          families.add(fam);
          famByParents[entry.key] = fam;
        }
        fam.children.add(c.id);
        childFam.putIfAbsent(c.id, () => []).add((fam, entry.value.first.type));
      }
    }

    final out = StringBuffer();
    void line(int level, String tag, [String? value]) {
      out.write('$level $tag');
      if (value != null && value.isNotEmpty) out.write(' ${value.replaceAll('\n', ' ')}');
      out.write('\n');
    }

    line(0, 'HEAD');
    line(1, 'GEDC');
    line(2, 'VERS', version == GedcomVersion.v7 ? '7.0' : '5.5.1');
    if (version == GedcomVersion.v551) {
      line(2, 'FORM', 'LINEAGE-LINKED');
      line(1, 'CHAR', 'UTF-8');
    }
    line(1, 'SOUR', 'FAMILY_TREE_APP');
    line(2, 'NAME', 'Family Tree');

    for (final p in people) {
      final hide = hideLivingDetails && p.isProbablyLiving(now);
      line(0, '${indi[p.id]} INDI');
      final given = [p.givenName, p.middleName].where((s) => s.isNotEmpty).join(' ');
      line(1, 'NAME', '${[p.nameInitials, given].where((s) => s.isNotEmpty).join(' ')} /${p.familyName}/');
      if (given.isNotEmpty) line(2, 'GIVN', given);
      if (p.familyName.isNotEmpty) line(2, 'SURN', p.familyName);
      if (p.nameInitials.isNotEmpty) line(2, 'NPFX', p.nameInitials);
      if (p.nickname.isNotEmpty) line(2, 'NICK', p.nickname);
      line(1, 'SEX', switch (p.gender) {
        Gender.male => 'M',
        Gender.female => 'F',
        Gender.other => 'X',
        Gender.unknown => 'U',
      });
      if (!hide && (p.birth != null || p.birthPlace.isNotEmpty)) {
        line(1, 'BIRT');
        if (p.birth != null) line(2, 'DATE', date(p.birth!));
        if (p.birthPlace.isNotEmpty) line(2, 'PLAC', p.birthPlace);
      }
      if (p.isDeceased) {
        line(1, 'DEAT', p.death == null && p.deathPlace.isEmpty ? 'Y' : null);
        if (p.death != null) line(2, 'DATE', date(p.death!));
        if (p.deathPlace.isNotEmpty) line(2, 'PLAC', p.deathPlace);
      }
      if (!hide && p.notes.isNotEmpty) line(1, 'NOTE', p.notes);
      for (final (fam, type) in childFam[p.id] ?? const <(_Fam, ParentType)>[]) {
        line(1, 'FAMC', fam.id);
        final pedi = switch (type) {
          ParentType.biological => 'BIRTH',
          ParentType.adopted => 'ADOPTED',
          ParentType.foster => 'FOSTER',
          _ => 'OTHER',
        };
        if (pedi != 'BIRTH') line(2, 'PEDI', pedi);
      }
      for (final fam in families.where((f) => f.parents.contains(p.id))) {
        line(1, 'FAMS', fam.id);
      }
    }

    for (final f in families) {
      line(0, '${f.id} FAM');
      final parents = f.parents.map((id) => graph[id]!).toList();
      final husb = parents.firstWhere((p) => p.gender == Gender.male, orElse: () => parents.first);
      final rest = parents.where((p) => p != husb).toList();
      line(1, 'HUSB', indi[husb.id]);
      if (rest.isNotEmpty) line(1, 'WIFE', indi[rest.first.id]);
      for (final c in f.children) {
        line(1, 'CHIL', indi[c]);
      }
      final ps = f.partnership;
      if (ps != null) {
        final hidden = hideLivingDetails && parents.every((p) => p.isProbablyLiving(now));
        line(1, 'MARR', ps.start == null || hidden ? 'Y' : null);
        if (ps.start != null && !hidden) line(2, 'DATE', date(ps.start!));
        if (ps.status == PartnershipStatus.divorced) line(1, 'DIV', 'Y');
      }
    }
    line(0, 'TRLR');
    return out.toString();
  }

  String date(FuzzyDate d) {
    String one(int y, int? m, int? day) {
      if (m == null) return '$y';
      if (day == null) return '${_months[m - 1]} $y';
      return '$day ${_months[m - 1]} $y';
    }

    final base = one(d.year, d.month, d.day);
    return switch (d.qualifier) {
      DateQualifier.exact => base,
      DateQualifier.about => 'ABT $base',
      DateQualifier.before => 'BEF $base',
      DateQualifier.after => 'AFT $base',
      DateQualifier.between => 'BET $base AND ${one(d.year2 ?? d.year, d.month2, d.day2)}',
    };
  }
}

class _Fam {
  _Fam(this.id, this.parents, this.partnership);
  final String id;
  final List<String> parents;
  final Partnership? partnership;
  final children = <String>[];
}

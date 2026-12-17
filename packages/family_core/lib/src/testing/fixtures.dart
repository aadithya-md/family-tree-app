import 'dart:math';

import '../model/entities.dart';
import '../model/family_graph.dart';
import '../model/fuzzy_date.dart';

class FamilyBuilder {
  final people = <Person>[];
  final parentChild = <ParentChild>[];
  final partnerships = <Partnership>[];
  final siblings = <SiblingLink>[];

  String person(String id, Gender g, {int? born, int? died, int? month, int? day, int? birthOrder, String? family}) {
    people.add(
      Person(
        id: id,
        givenName: id[0].toUpperCase() + id.substring(1),
        familyName: family ?? '',
        gender: g,
        birth: born == null ? null : FuzzyDate(year: born, month: month, day: day),
        death: died == null ? null : FuzzyDate(year: died),
        living: died == null ? Living.unknown : Living.no,
        birthOrder: birthOrder,
      ),
    );
    return id;
  }

  void marry(String a, String b, {PartnershipStatus status = PartnershipStatus.married, int order = 0}) {
    partnerships.add(Partnership(id: 'p-$a-$b', personA: a, personB: b, status: status, sortOrder: order));
  }

  void child(String parent, String child, {ParentType type = ParentType.biological}) {
    parentChild.add(ParentChild(parentId: parent, childId: child, type: type));
  }

  void children(List<String> parents, List<String> kids, {ParentType type = ParentType.biological}) {
    for (final k in kids) {
      for (final p in parents) {
        child(p, k, type: type);
      }
    }
  }

  void sibling(String a, String b, {SiblingType type = SiblingType.full}) {
    siblings.add(SiblingLink(personA: a, personB: b, type: type));
  }

  FamilyGraph build() => FamilyGraph(people: people, parentChild: parentChild, partnerships: partnerships, siblings: siblings);
}

/// The family shown on the design canvas, with “aadi” as me.
FamilyBuilder designFamily() {
  final f = FamilyBuilder();
  f.person('krishnan', Gender.male, born: 1932, died: 2009);
  f.person('saraswathi', Gender.female, born: 1938);
  f.person('gopal', Gender.male, born: 1935, died: 2018);
  f.person('kamala', Gender.female, born: 1940);
  f.person('mohan', Gender.male, born: 1958);
  f.person('ravi', Gender.male, born: 1962);
  f.person('lakshmi', Gender.female, born: 1966);
  f.person('geetha', Gender.female, born: 1970);
  f.person('arjun', Gender.male, born: 1994);
  f.person('aadi', Gender.male, born: 1990);
  f.person('meera', Gender.female, born: 1991);
  f.person('diya', Gender.female, born: 2020);
  f.marry('krishnan', 'saraswathi');
  f.marry('gopal', 'kamala');
  f.marry('ravi', 'lakshmi');
  f.marry('aadi', 'meera');
  f.children(['krishnan', 'saraswathi'], ['mohan', 'ravi']);
  f.children(['gopal', 'kamala'], ['lakshmi', 'geetha']);
  f.children(['ravi', 'lakshmi'], ['aadi', 'arjun']);
  f.children(['aadi', 'meera'], ['diya']);
  return f;
}

/// A random but valid family of about [size] people, grown generation by generation.
/// Returns the builder and the id of a person in the middle generation to use as “me”.
(FamilyBuilder, String) randomFamily(int size, {int seed = 1}) {
  final rnd = Random(seed);
  final f = FamilyBuilder();
  var n = 0;
  String newPerson(Gender g, int born) => f.person('p${n++}', g, born: born, month: 1 + rnd.nextInt(12), day: 1 + rnd.nextInt(28));

  final founders = <(String, String, int)>[];
  for (var i = 0; i < max(1, size ~/ 40); i++) {
    final born = 1900 + rnd.nextInt(10);
    final h = newPerson(Gender.male, born);
    final w = newPerson(Gender.female, born + 2);
    f.marry(h, w);
    founders.add((h, w, born));
  }
  var couples = founders;
  String? me;
  while (n < size && couples.isNotEmpty) {
    final next = <(String, String, int)>[];
    for (final (h, w, born) in couples) {
      final kids = 1 + rnd.nextInt(4);
      for (var k = 0; k < kids && n < size; k++) {
        final g = rnd.nextBool() ? Gender.male : Gender.female;
        final kb = born + 22 + k * 2 + rnd.nextInt(2);
        final c = newPerson(g, kb);
        f.children([h, w], [c]);
        me ??= next.isNotEmpty ? c : null;
        if (n < size && rnd.nextDouble() < 0.8) {
          final spouse = newPerson(g == Gender.male ? Gender.female : Gender.male, kb + rnd.nextInt(3));
          if (g == Gender.male) {
            f.marry(c, spouse);
            next.add((c, spouse, kb));
          } else {
            f.marry(spouse, c);
            next.add((spouse, c, kb));
          }
        }
      }
    }
    couples = next;
  }
  return (f, me ?? f.people.first.id);
}

/// A real 22-person family shape reported from a phone: two grandparent couples, in-law parents
/// on both sides of two marriages, cousins and a great-grandchild generation.
FamilyBuilder reportedFamily22() {
  final f = FamilyBuilder();
  f.person('george', Gender.male, born: 1930, died: 2000);
  f.person('saramma', Gender.female, born: 1935);
  f.person('varkichan', Gender.male, born: 1932);
  f.person('annie', Gender.female, born: 1936);
  f.person('appa', Gender.male, born: 1955);
  f.person('amma', Gender.female, born: 1960);
  f.person('gigi', Gender.female, born: 1962);
  f.person('sunil', Gender.male, born: 1958);
  f.person('sony', Gender.male, born: 1964, died: 2015);
  f.person('ancy', Gender.female, born: 1966);
  f.person('saji', Gender.male, born: 1960);
  f.person('cini', Gender.female, born: 1964);
  f.person('pappa', Gender.male, born: 1955);
  f.person('aji', Gender.male, born: 1984);
  f.person('merin', Gender.female, born: 1986);
  f.person('ani', Gender.male, born: 1988);
  f.person('anna', Gender.female, born: 1990);
  f.person('minna', Gender.female, born: 1994);
  f.person('abel', Gender.male, born: 1990);
  f.person('emil', Gender.male, born: 1993);
  f.person('annas', Gender.female, born: 1995);
  f.person('jeevan', Gender.male, born: 2015);
  f.marry('george', 'saramma');
  f.marry('varkichan', 'annie');
  f.children(['george', 'saramma'], ['appa', 'gigi']);
  f.children(['varkichan', 'annie'], ['amma', 'sony']);
  f.marry('appa', 'amma');
  f.marry('sunil', 'gigi');
  f.marry('sony', 'ancy');
  f.marry('saji', 'cini');
  f.children(['appa', 'amma'], ['aji', 'ani']);
  f.children(['sunil', 'gigi'], ['abel', 'emil']);
  f.children(['sony', 'ancy'], ['annas']);
  f.children(['saji', 'cini'], ['anna', 'minna']);
  f.child('pappa', 'merin');
  f.marry('aji', 'merin');
  f.marry('ani', 'anna');
  f.children(['aji', 'merin'], ['jeevan']);
  return f;
}

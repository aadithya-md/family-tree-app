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

/// 22 people: two grandparent couples, in-law parents
/// on both sides of two marriages, cousins and a great-grandchild generation.
FamilyBuilder twoSidedFamily22() {
  final f = FamilyBuilder();
  f.person('pgf', Gender.male, born: 1930, died: 2000);
  f.person('pgm', Gender.female, born: 1935);
  f.person('mgf', Gender.male, born: 1932);
  f.person('mgm', Gender.female, born: 1936);
  f.person('father', Gender.male, born: 1955);
  f.person('mother', Gender.female, born: 1960);
  f.person('fatherSister', Gender.female, born: 1962);
  f.person('fatherSisterHusband', Gender.male, born: 1958);
  f.person('motherBrother', Gender.male, born: 1964, died: 2015);
  f.person('motherBrotherWife', Gender.female, born: 1966);
  f.person('wifeFather', Gender.male, born: 1960);
  f.person('wifeMother', Gender.female, born: 1964);
  f.person('brotherWifeFather', Gender.male, born: 1955);
  f.person('brother', Gender.male, born: 1984);
  f.person('brotherWife', Gender.female, born: 1986);
  f.person('me', Gender.male, born: 1988);
  f.person('wife', Gender.female, born: 1990);
  f.person('wifeSister', Gender.female, born: 1994);
  f.person('cousinOne', Gender.male, born: 1990);
  f.person('cousinTwo', Gender.male, born: 1993);
  f.person('cousinThree', Gender.female, born: 1995);
  f.person('nephew', Gender.male, born: 2015);
  f.marry('pgf', 'pgm');
  f.marry('mgf', 'mgm');
  f.children(['pgf', 'pgm'], ['father', 'fatherSister']);
  f.children(['mgf', 'mgm'], ['mother', 'motherBrother']);
  f.marry('father', 'mother');
  f.marry('fatherSisterHusband', 'fatherSister');
  f.marry('motherBrother', 'motherBrotherWife');
  f.marry('wifeFather', 'wifeMother');
  f.children(['father', 'mother'], ['brother', 'me']);
  f.children(['fatherSisterHusband', 'fatherSister'], ['cousinOne', 'cousinTwo']);
  f.children(['motherBrother', 'motherBrotherWife'], ['cousinThree']);
  f.children(['wifeFather', 'wifeMother'], ['wife', 'wifeSister']);
  f.child('brotherWifeFather', 'brotherWife');
  f.marry('brother', 'brotherWife');
  f.marry('me', 'wife');
  f.children(['brother', 'brotherWife'], ['nephew']);
  return f;
}

/// About 60 people: “me” with an elder brother, cousins on both sides, and a partner whose own
/// parents each have several siblings with families. Few people have birth dates.
FamilyBuilder largeInLawFamily() {
  final f = FamilyBuilder();
  var n = 0;
  String couple(String child, Gender g) {
    final spouse = f.person('s${n++}', g == Gender.male ? Gender.female : Gender.male);
    g == Gender.male ? f.marry(child, spouse) : f.marry(spouse, child);
    return spouse;
  }

  // One grandparent couple whose first child is given; the others marry and have two children.
  void grandparents(String key, String child, int siblings) {
    f.person('$key-gf', Gender.male);
    f.person('$key-gm', Gender.female);
    f.marry('$key-gf', '$key-gm');
    f.children(['$key-gf', '$key-gm'], [child]);
    for (var i = 0; i < siblings; i++) {
      final g = i.isEven ? Gender.female : Gender.male;
      final s = f.person('$key-$i', g);
      f.children(['$key-gf', '$key-gm'], [s]);
      final spouse = couple(s, g);
      final kids = [f.person('$key-$i-a', Gender.male), f.person('$key-$i-b', Gender.female)];
      f.children([s, spouse], kids);
      if (i == 0) f.children([kids[0], couple(kids[0], Gender.male)], [f.person('$key-$i-c', Gender.male)]);
    }
  }

  // “me” is added first, as in onboarding, so ids can't stand in for birth order.
  f.person('a-me', Gender.male, born: 1990);
  f.person('b-brother', Gender.male, born: 1986);
  f.person('father', Gender.male);
  f.person('mother', Gender.female);
  f.marry('father', 'mother');
  f.children(['father', 'mother'], ['a-me', 'b-brother']);
  f.person('brotherWife', Gender.female);
  f.marry('b-brother', 'brotherWife');
  f.person('brotherWifeFather', Gender.male);
  f.child('brotherWifeFather', 'brotherWife');
  f.children(['b-brother', 'brotherWife'], [f.person('nephew', Gender.male)]);
  f.person('wife', Gender.female);
  f.marry('a-me', 'wife');
  f.person('wifeFather', Gender.male);
  f.person('wifeMother', Gender.female);
  f.marry('wifeFather', 'wifeMother');
  f.children(['wifeFather', 'wifeMother'], ['wife', f.person('wifeSister', Gender.female)]);
  grandparents('pat', 'father', 1);
  grandparents('mat', 'mother', 1);
  grandparents('wpat', 'wifeFather', 3);
  grandparents('wmat', 'wifeMother', 3);
  return f;
}

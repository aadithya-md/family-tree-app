import 'package:family_core/family_core.dart';
import 'package:family_core/testing.dart';
import 'package:test/test.dart';

void main() {
  const en = EnglishNamer();
  final ml = MalayalamNamer();

  group('design family, viewed from Aadi', () {
    final f = designFamily();
    final g = f.build();
    final rel = KinshipEngine(g).relationsFrom('aadi');

    final golden = <String, (String, String)>{
      'aadi': ('You', 'Njan'),
      'ravi': ('father', 'Achan'),
      'lakshmi': ('mother', 'Amma'),
      'saraswathi': ('grandmother', 'Achamma'),
      'kamala': ('grandmother', 'Ammamma'),
      'krishnan': ('grandfather', 'Achachan'),
      'gopal': ('grandfather', 'Appooppan'),
      'mohan': ('uncle', 'Valiyachan'),
      'geetha': ('aunt', 'Cheriyamma'),
      'arjun': ('brother', 'Aniyan'),
      'meera': ('wife', 'Bharya'),
      'diya': ('daughter', 'Makal'),
    };
    for (final e in golden.entries) {
      test('${e.key} is ${e.value.$1} / ${e.value.$2}', () {
        final r = rel[e.key]!;
        expect(en.name(r), e.value.$1);
        expect(ml.name(r).term.latin, e.value.$2);
      });
    }

    test('sides', () {
      expect(rel['saraswathi']!.side, FamilySide.father);
      expect(rel['geetha']!.side, FamilySide.mother);
      expect(rel['diya']!.side, FamilySide.own);
    });

    test('Malayalam script is shown', () {
      expect(ml.name(rel['ravi']!).term.script, 'അച്ഛൻ');
    });
  });

  group('English rules', () {
    late FamilyBuilder f;
    setUp(() {
      f = FamilyBuilder();
      f.person('gg', Gender.male, born: 1880);
      f.person('g1', Gender.male, born: 1910);
      f.person('g2', Gender.female, born: 1912);
      f.person('dad', Gender.male, born: 1940);
      f.person('aunt', Gender.female, born: 1944);
      f.person('me', Gender.female, born: 1970);
      f.person('cousin', Gender.male, born: 1972);
      f.person('cousinKid', Gender.female, born: 2000);
      f.person('husband', Gender.male, born: 1968);
      f.person('fil', Gender.male, born: 1940);
      f.person('sil', Gender.female, born: 1972);
      f.person('son', Gender.male, born: 1995);
      f.person('dil', Gender.female, born: 1996);
      f.person('gs', Gender.male, born: 2020);
      f.person('stepmum', Gender.female, born: 1950);
      f.person('adopted', Gender.female, born: 2001);
      f.child('gg', 'g1');
      f.children(['g1', 'g2'], ['dad', 'aunt']);
      f.child('dad', 'me');
      f.child('aunt', 'cousin');
      f.child('cousin', 'cousinKid');
      f.marry('me', 'husband');
      f.children(['fil'], ['husband', 'sil']);
      f.children(['me', 'husband'], ['son']);
      f.child('me', 'adopted', type: ParentType.adopted);
      f.marry('son', 'dil');
      f.child('son', 'gs');
      f.marry('dad', 'stepmum');
    });

    String name(String target) => en.name(KinshipEngine(f.build()).relation('me', target)!);

    test('ancestors', () {
      expect(name('g1'), 'grandfather');
      expect(name('gg'), 'great-grandfather');
    });
    test('cousins', () {
      expect(name('cousin'), 'first cousin');
      expect(name('cousinKid'), 'first cousin once removed');
    });
    test('in-laws', () {
      expect(name('fil'), 'father-in-law');
      expect(name('sil'), 'sister-in-law');
      expect(name('dil'), 'daughter-in-law');
    });
    test('step and adopted', () {
      expect(name('stepmum'), 'stepmother');
      expect(name('adopted'), 'adopted daughter');
    });
    test('descendants', () {
      expect(name('gs'), 'grandson');
    });
    test('aunt', () => expect(name('aunt'), 'aunt'));
  });

  group('Malayalam', () {
    test('unknown relative age gives a neutral term and an age hint', () {
      final f = FamilyBuilder();
      f.person('dad', Gender.male);
      f.person('me', Gender.male);
      f.person('uncle', Gender.male);
      f.person('gf', Gender.male);
      f.children(['gf'], ['dad', 'uncle']);
      f.child('dad', 'me');
      final r = KinshipEngine(f.build()).relation('me', 'uncle')!;
      final label = ml.name(r);
      expect(label.needsAgeHint, isTrue);
      expect(label.term.latin, 'Achante Sahodaran');
    });

    test('birth order decides when dates are missing', () {
      final f = FamilyBuilder();
      f.person('gf', Gender.male);
      f.person('dad', Gender.male, birthOrder: 2);
      f.person('uncle', Gender.male, birthOrder: 1);
      f.person('me', Gender.male);
      f.children(['gf'], ['dad', 'uncle']);
      f.child('dad', 'me');
      final r = KinshipEngine(f.build()).relation('me', 'uncle')!;
      expect(ml.name(r).term.latin, 'Valiyachan');
    });

    test('cousins are named by age against me', () {
      final f = designFamily();
      f.person('cousin', Gender.female, born: 1985);
      f.child('mohan', 'cousin');
      final r = KinshipEngine(f.build()).relation('aadi', 'cousin')!;
      expect(ml.name(r).term.latin, 'Chechi');
    });

    test('descriptive fallback', () {
      final f = designFamily();
      f.person('grandson', Gender.male, born: 2045);
      f.person('dil', Gender.female, born: 2021);
      f.child('diya', 'grandson');
      f.marry('dil', 'grandson');
      final r = KinshipEngine(f.build()).relation('aadi', 'dil')!;
      final label = ml.name(r);
      expect(label.descriptive, isTrue);
      expect(label.term.latin, 'Kochumakante Bharya');
      expect(label.term.script, 'കൊച്ചുമകന്റെ ഭാര്യ');
    });
  });

  group('validation', () {
    test('rejects loops, third birth parent and parent born after child', () {
      final f = designFamily();
      f.person('x', Gender.female, born: 1965);
      final v = GraphValidator(f.build());
      expect(v.checkParentChild('aadi', 'ravi', ParentType.biological), isNotNull);
      expect(v.checkParentChild('x', 'aadi', ParentType.biological), isNotNull);
      expect(v.checkParentChild('x', 'aadi', ParentType.step), isNull);
      expect(v.checkPartnership('aadi', 'krishnan'), isNotNull);
    });
  });
}

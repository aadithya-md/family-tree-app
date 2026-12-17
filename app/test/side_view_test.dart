import 'package:family_core/family_core.dart';
import 'package:family_core/testing.dart';
import 'package:family_tree/features/tree/tree_controller.dart';
import 'package:flutter_test/flutter_test.dart';

Set<String> sideView(FamilyGraph g, String focus, SideFilter filter) {
  final rel = KinshipEngine(g).relationsFrom(focus);
  return TreeLayoutEngine(g).layout(focus, include: (id) => inSideView(rel[id], filter)).nodes.map((n) => n.personId).toSet();
}

void main() {
  late FamilyGraph g;
  setUp(() {
    final f = designFamily();
    f.person('meeraDad', Gender.male, born: 1960);
    f.person('meeraMum', Gender.female, born: 1963);
    f.marry('meeraDad', 'meeraMum');
    f.children(['meeraDad', 'meeraMum'], ['meera']);
    g = f.build();
  });

  test('centred on my wife, her mother’s side is her mother’s family, not mine', () {
    final ids = sideView(g, 'meera', SideFilter.mother);
    expect(ids, containsAll(['meera', 'meeraMum', 'aadi', 'diya']));
    expect(ids, isNot(contains('meeraDad')));
    expect(ids, isNot(contains('lakshmi')), reason: 'my mother is not on Meera’s mother’s side');
    expect(ids, isNot(contains('ravi')));
  });

  test('centred on me, a side view leaves out my partner’s parents', () {
    final ids = sideView(g, 'aadi', SideFilter.mother);
    expect(ids, containsAll(['aadi', 'lakshmi', 'kamala', 'geetha', 'meera', 'diya', 'arjun']));
    expect(ids, isNot(contains('meeraMum')));
    expect(ids, isNot(contains('ravi')));
  });

  test('sides follow the centred person', () {
    final fromMeera = KinshipEngine(g).relationsFrom('meera');
    expect(fromMeera['meeraMum']!.side, FamilySide.mother);
    expect(fromMeera['lakshmi']!.side, FamilySide.own);
  });
}

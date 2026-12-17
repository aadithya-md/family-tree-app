import 'package:family_core/family_core.dart';
import 'package:family_tree/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('leading initials split off the given name', () {
    expect(splitLeadingInitials('M George'), ('M', 'George'));
    expect(splitLeadingInitials('K. P. Ravi'), ('K. P.', 'Ravi'));
    expect(splitLeadingInitials('George'), isNull);
    expect(splitLeadingInitials('Mary Saji'), isNull);
    expect(splitLeadingInitials('M'), isNull);
  });

  test('initials come first in the full name; the tree shows the given name', () {
    const p = Person(id: '1', givenName: 'George', nameInitials: 'M', familyName: '');
    expect(p.fullName, 'M George');
    expect(p.displayName, 'George');
    expect(p.initials, 'G');
    final ged = GedcomWriter(FamilyGraph(people: [p], parentChild: const [], partnerships: const []), hideLivingDetails: false).write();
    expect(ged, contains('1 NAME M George //'));
    expect(ged, contains('2 NPFX M'));
  });
}

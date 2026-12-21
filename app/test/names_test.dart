import 'package:family_core/family_core.dart';
import 'package:family_tree/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('leading initials split off the given name', () {
    expect(splitLeadingInitials('K Thomas'), ('K', 'Thomas'));
    expect(splitLeadingInitials('K. P. Ravi'), ('K. P.', 'Ravi'));
    expect(splitLeadingInitials('Thomas'), isNull);
    expect(splitLeadingInitials('Mary Paul'), isNull);
    expect(splitLeadingInitials('K'), isNull);
  });

  test('initials come first in the full name; the tree shows the given name', () {
    const p = Person(id: '1', givenName: 'Thomas', nameInitials: 'K', familyName: '');
    expect(p.fullName, 'K Thomas');
    expect(p.displayName, 'Thomas');
    expect(p.initials, 'T');
    final ged = GedcomWriter(FamilyGraph(people: [p], parentChild: const [], partnerships: const []), hideLivingDetails: false).write();
    expect(ged, contains('1 NAME K Thomas //'));
    expect(ged, contains('2 NPFX K'));
  });

  test('lists show the family name for someone next to their full name', () {
    expect(const Person(id: 'a', givenName: 'Hari', familyName: 'Nair', nickname: 'Unni').listName, 'Unni · Hari Nair');
    expect(const Person(id: 'a', givenName: 'Hari', familyName: 'Nair', nickname: 'Hari').listName, 'Hari Nair');
    expect(const Person(id: 'a', givenName: 'Hari').listName, 'Hari');
  });

  test('initials skip punctuation', () => expect(const Person(id: 'a', givenName: 'Ravi', familyName: '(Paul)').initials, 'RP'));
}

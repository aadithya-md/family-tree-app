import 'package:family_core/family_core.dart';
import 'package:family_core/testing.dart';
import 'package:test/test.dart';

void main() {
  test('design family exports as GEDCOM 7 with families, children and dates', () {
    final f = designFamily();
    f.person('adopted', Gender.female, born: 2022);
    f.child('aadi', 'adopted', type: ParentType.adopted);
    final ged = GedcomWriter(f.build(), hideLivingDetails: false, now: DateTime(2026)).write();
    expect(ged, startsWith('0 HEAD\n1 GEDC\n2 VERS 7.0\n'));
    expect(ged.trim(), endsWith('0 TRLR'));
    expect(RegExp(r'^0 @I\d+@ INDI$', multiLine: true).allMatches(ged).length, 13);
    expect(ged, contains('1 NAME Krishnan //'));
    expect(ged, contains('1 DEAT\n2 DATE 2009'));
    expect(ged, contains('2 PEDI ADOPTED'));
    final fams = RegExp(r'^0 @F\d+@ FAM$', multiLine: true).allMatches(ged).length;
    expect(fams, greaterThanOrEqualTo(4));
    expect(RegExp(r'^1 CHIL ', multiLine: true).allMatches(ged).length, 8);
  });

  test('living people keep only their names by default', () {
    final ged = GedcomWriter(designFamily().build(), now: DateTime(2026)).write();
    expect(ged, isNot(contains('2 DATE 1990')), reason: 'Aadi is living');
    expect(ged, contains('2 DATE 1932'), reason: 'Krishnan has died');
  });

  test('fuzzy dates map to GEDCOM qualifiers', () {
    final w = GedcomWriter(designFamily().build());
    expect(w.date(const FuzzyDate(year: 1950, qualifier: DateQualifier.about)), 'ABT 1950');
    expect(w.date(const FuzzyDate(year: 1950, month: 3, day: 12)), '12 MAR 1950');
    expect(w.date(const FuzzyDate(year: 1950, qualifier: DateQualifier.between, year2: 1955)), 'BET 1950 AND 1955');
  });

  test('5.5.1 header for older apps', () {
    final ged = GedcomWriter(designFamily().build(), version: GedcomVersion.v551).write();
    expect(ged, contains('2 VERS 5.5.1\n2 FORM LINEAGE-LINKED\n1 CHAR UTF-8'));
  });
}

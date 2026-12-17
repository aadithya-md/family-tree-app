enum DateQualifier { exact, about, before, after, between }

/// A possibly uncertain date. Maps one to one onto GEDCOM ABT, BEF, AFT and BET … AND.
class FuzzyDate implements Comparable<FuzzyDate> {
  const FuzzyDate({
    required this.year,
    this.month,
    this.day,
    this.qualifier = DateQualifier.exact,
    this.year2,
    this.month2,
    this.day2,
  });

  factory FuzzyDate.fromDateTime(DateTime d) =>
      FuzzyDate(year: d.year, month: d.month, day: d.day);

  final int year;
  final int? month;
  final int? day;
  final DateQualifier qualifier;
  final int? year2;
  final int? month2;
  final int? day2;

  bool get isPrecise => qualifier == DateQualifier.exact && month != null && day != null;

  /// Sortable integer key, yyyymmdd with unknown parts at the middle of their range.
  int get sortKey => year * 10000 + (month ?? 6) * 100 + (day ?? 15);

  /// Whether [this] is certainly before [other], or null when the precision cannot decide.
  bool? isBefore(FuzzyDate other) {
    if (qualifier != DateQualifier.exact || other.qualifier != DateQualifier.exact) {
      if ((year - other.year).abs() > 5) return year < other.year;
      return null;
    }
    if (year != other.year) return year < other.year;
    if (month == null || other.month == null) return null;
    if (month != other.month) return month! < other.month!;
    if (day == null || other.day == null) return null;
    if (day != other.day) return day! < other.day!;
    return null;
  }

  DateTime toDateTime() => DateTime(year, month ?? 1, day ?? 1);

  Map<String, Object?> toJson() => {
        'year': year,
        if (month != null) 'month': month,
        if (day != null) 'day': day,
        'qualifier': qualifier.name,
        if (year2 != null) 'year2': year2,
        if (month2 != null) 'month2': month2,
        if (day2 != null) 'day2': day2,
      };

  static FuzzyDate? fromJson(Object? json) {
    if (json is! Map) return null;
    return FuzzyDate(
      year: json['year'] as int,
      month: json['month'] as int?,
      day: json['day'] as int?,
      qualifier: DateQualifier.values.byName(json['qualifier'] as String? ?? 'exact'),
      year2: json['year2'] as int?,
      month2: json['month2'] as int?,
      day2: json['day2'] as int?,
    );
  }

  String format() {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    String one(int y, int? m, int? d) {
      if (m == null) return '$y';
      if (d == null) return '${months[m - 1]} $y';
      return '$d ${months[m - 1]} $y';
    }

    final base = one(year, month, day);
    return switch (qualifier) {
      DateQualifier.exact => base,
      DateQualifier.about => 'about $base',
      DateQualifier.before => 'before $base',
      DateQualifier.after => 'after $base',
      DateQualifier.between => 'between $base and ${one(year2 ?? year, month2, day2)}',
    };
  }

  @override
  int compareTo(FuzzyDate other) => sortKey.compareTo(other.sortKey);

  @override
  bool operator ==(Object other) =>
      other is FuzzyDate &&
      other.year == year &&
      other.month == month &&
      other.day == day &&
      other.qualifier == qualifier &&
      other.year2 == year2 &&
      other.month2 == month2 &&
      other.day2 == day2;

  @override
  int get hashCode => Object.hash(year, month, day, qualifier, year2, month2, day2);

  @override
  String toString() => format();
}

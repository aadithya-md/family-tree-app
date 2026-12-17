import 'package:family_core/family_core.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

class GenderPicker extends StatelessWidget {
  const GenderPicker({super.key, required this.value, required this.onChanged});
  final Gender value;
  final ValueChanged<Gender> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<Gender>(
          segments: const [
            ButtonSegment(value: Gender.male, label: Text('Male')),
            ButtonSegment(value: Gender.female, label: Text('Female')),
            ButtonSegment(value: Gender.other, label: Text('Other')),
          ],
          emptySelectionAllowed: true,
          selected: value == Gender.unknown ? const {} : {value},
          onSelectionChanged: (s) => onChanged(s.isEmpty ? Gender.unknown : s.first),
        ),
      );
}

enum DateCertainty { exact, yearOnly, about }

/// Date with the design's “How sure is this date?” choices, which are a subset of [FuzzyDate].
class FuzzyDateField extends StatelessWidget {
  const FuzzyDateField({super.key, required this.label, required this.value, required this.onChanged, this.showCertainty = true});

  final String label;
  final FuzzyDate? value;
  final ValueChanged<FuzzyDate?> onChanged;
  final bool showCertainty;

  DateCertainty get _certainty {
    final v = value;
    if (v == null) return DateCertainty.exact;
    if (v.qualifier == DateQualifier.about) return DateCertainty.about;
    if (v.month == null) return DateCertainty.yearOnly;
    return DateCertainty.exact;
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    if (_certainty == DateCertainty.exact) {
      final d = await showDatePicker(
        context: context,
        firstDate: DateTime(1700),
        lastDate: now,
        initialDate: value?.toDateTime() ?? DateTime(now.year - 30),
        initialDatePickerMode: DatePickerMode.year,
      );
      if (d != null) onChanged(FuzzyDate.fromDateTime(d));
      return;
    }
    final year = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(label),
        content: SizedBox(
          width: 300,
          height: 320,
          child: YearPicker(
            firstDate: DateTime(1700),
            lastDate: now,
            selectedDate: DateTime(value?.year ?? now.year - 30),
            onChanged: (d) => Navigator.pop(c, d.year),
          ),
        ),
      ),
    );
    if (year != null) {
      onChanged(FuzzyDate(year: year, qualifier: _certainty == DateCertainty.about ? DateQualifier.about : DateQualifier.exact));
    }
  }

  void _setCertainty(DateCertainty c) {
    final v = value;
    if (v == null) {
      return;
    }
    onChanged(switch (c) {
      DateCertainty.exact => FuzzyDate(year: v.year, month: v.month ?? 1, day: v.day ?? 1),
      DateCertainty.yearOnly => FuzzyDate(year: v.year),
      DateCertainty.about => FuzzyDate(year: v.year, qualifier: DateQualifier.about),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _pick(context),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: value == null
                  ? const Icon(Icons.calendar_today_outlined, size: 20)
                  : IconButton(tooltip: 'Clear', icon: const Icon(Icons.close, size: 20), onPressed: () => onChanged(null)),
            ),
            child: Text(value?.format() ?? 'Not set', style: TextStyle(color: value == null ? Palette.inkFaint : Palette.ink)),
          ),
        ),
        if (showCertainty && value != null) ...[
          const SizedBox(height: 8),
          const Text('How sure is this date?', style: TextStyle(fontSize: 13, color: Palette.inkSoft)),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<DateCertainty>(
              segments: const [
                ButtonSegment(value: DateCertainty.exact, label: Text('Exact')),
                ButtonSegment(value: DateCertainty.yearOnly, label: Text('Year only')),
                ButtonSegment(value: DateCertainty.about, label: Text('About')),
              ],
              selected: {_certainty},
              onSelectionChanged: (s) => _setCertainty(s.first),
            ),
          ),
        ],
      ],
    );
  }
}

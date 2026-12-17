import '../model/entities.dart';
import 'relation_path.dart';

/// Names a relation path in English with general rules (great-grandparent, first cousin once removed).
class EnglishNamer {
  const EnglishNamer();

  String name(Relation r) {
    if (r.isSelf) return 'You';
    final steps = r.steps;
    var i = 0;
    PathStep? spouseFirst;
    if (steps[i].kind == StepKind.partner) spouseFirst = steps[i++];
    var up = 0;
    final upSteps = <PathStep>[];
    while (i < steps.length && steps[i].kind == StepKind.parent) {
      upSteps.add(steps[i++]);
      up++;
    }
    PathStep? sibling;
    if (i < steps.length && steps[i].kind == StepKind.sibling) sibling = steps[i++];
    var down = 0;
    final downSteps = <PathStep>[];
    while (i < steps.length && steps[i].kind == StepKind.child) {
      downSteps.add(steps[i++]);
      down++;
    }
    PathStep? spouseLast;
    if (i < steps.length && steps[i].kind == StepKind.partner) spouseLast = steps[i++];
    if (i != steps.length || (up > 0 && down > 0 && sibling == null)) return describe(r);

    final target = steps.last;
    final a = up + (sibling != null ? 1 : 0);
    final b = down + (sibling != null ? 1 : 0);

    if (spouseFirst == null && spouseLast == null) {
      return _blood(a, b, target.gender, sibling, upSteps, downSteps);
    }
    if (a == 0 && b == 0) {
      // Only a partner step, or partner then partner: describe the latter.
      if (spouseFirst != null && spouseLast == null) return _spouse(spouseFirst);
      return describe(r);
    }
    if (spouseFirst != null && spouseLast == null) {
      if (a == 1 && b == 0) return _inLaw(_gendered(target.gender, 'father', 'mother', 'parent'));
      if (a == 1 && b == 1) return _inLaw(_gendered(target.gender, 'brother', 'sister', 'sibling'));
      if (a == 0 && b == 1) return 'step${_gendered(target.gender, 'son', 'daughter', 'child')}';
      return '${_spouse(spouseFirst)}’s ${_blood(a, b, target.gender, sibling, upSteps, downSteps)}';
    }
    if (spouseFirst == null && spouseLast != null) {
      if (a == 1 && b == 0) return 'step${_gendered(target.gender, 'father', 'mother', 'parent')}';
      if (a == 0 && b == 1) return _inLaw(_gendered(target.gender, 'son', 'daughter', 'child'));
      if (a == 1 && b == 1) return _inLaw(_gendered(target.gender, 'brother', 'sister', 'sibling'));
      if (b == 1 && a >= 2) return _blood(a, b, target.gender, null, const [], const []);
      final via = steps[steps.length - 2];
      return '${_blood(a, b, via.gender, sibling, upSteps, downSteps)}’s ${_spouse(spouseLast)}';
    }
    if (a == 1 && b == 1) return _inLaw(_gendered(target.gender, 'brother', 'sister', 'sibling'));
    return describe(r);
  }

  /// A step-by-step chain such as “Father’s wife’s brother”, used when no rule fits.
  String describe(Relation r) {
    final words = r.steps.map(stepWord).toList();
    if (words.isEmpty) return 'You';
    final s = words.join('’s ');
    return s[0].toUpperCase() + s.substring(1);
  }

  String stepWord(PathStep s) => switch (s.kind) {
        StepKind.parent => _gendered(s.gender, 'father', 'mother', 'parent'),
        StepKind.child => _gendered(s.gender, 'son', 'daughter', 'child'),
        StepKind.sibling => _gendered(s.gender, 'brother', 'sister', 'sibling'),
        StepKind.partner => _spouse(s),
      };

  String _spouse(PathStep s) {
    final w = _gendered(s.gender, 'husband', 'wife', 'partner');
    return s.former ? 'former $w' : w;
  }

  String _inLaw(String w) => '$w-in-law';

  String _blood(int a, int b, Gender g, PathStep? sibling, List<PathStep> ups, List<PathStep> downs) {
    String word;
    if (a == 0 && b == 0) return 'You';
    if (b == 0) {
      word = _ancestor(a, g);
      if (a == 1) word = _parentPrefix(ups.first.parentType, word);
    } else if (a == 0) {
      word = _descendant(b, g);
      if (b == 1) word = _childPrefix(downs.first.parentType, word);
    } else if (a == 1 && b == 1) {
      word = _gendered(g, 'brother', 'sister', 'sibling');
      if (sibling?.siblingType == SiblingType.half) word = 'half-$word';
      if (sibling?.siblingType == SiblingType.step) word = 'step$word';
    } else if (a == 1) {
      word = '${_greats(b - 2)}${_gendered(g, 'nephew', 'niece', 'nephew or niece')}';
    } else if (b == 1) {
      word = '${_greats(a - 2)}${_gendered(g, 'uncle', 'aunt', 'uncle or aunt')}';
    } else {
      final degree = (a < b ? a : b) - 1;
      final removed = (a - b).abs();
      word = '${_ordinal(degree)} cousin';
      if (removed == 1) word += ' once removed';
      if (removed == 2) word += ' twice removed';
      if (removed > 2) word += ' $removed times removed';
    }
    return word;
  }

  String _parentPrefix(ParentType? t, String w) => switch (t) {
        ParentType.adopted => 'adoptive $w',
        ParentType.step => 'step$w',
        ParentType.foster => 'foster $w',
        ParentType.guardian => 'guardian',
        _ => w,
      };

  String _childPrefix(ParentType? t, String w) => switch (t) {
        ParentType.adopted => 'adopted $w',
        ParentType.step => 'step$w',
        ParentType.foster => 'foster $w',
        ParentType.guardian => 'ward',
        _ => w,
      };

  String _ancestor(int n, Gender g) {
    final base = _gendered(g, 'father', 'mother', 'parent');
    if (n == 1) return base;
    return '${_greats(n - 2)}grand$base';
  }

  String _descendant(int n, Gender g) {
    final base = _gendered(g, 'son', 'daughter', 'child');
    if (n == 1) return base;
    return '${_greats(n - 2)}grand$base';
  }

  String _greats(int n) {
    if (n <= 0) return '';
    if (n <= 2) return 'great-' * n;
    return '$n× great-';
  }

  String _ordinal(int n) {
    const words = ['first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth', 'ninth', 'tenth'];
    return n >= 1 && n <= words.length ? words[n - 1] : '${n}th';
  }

  String _gendered(Gender g, String male, String female, String other) => switch (g) {
        Gender.male => male,
        Gender.female => female,
        _ => other,
      };
}

String capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

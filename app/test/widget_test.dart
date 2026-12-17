import 'package:family_tree/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme uses the design green', () {
    expect(buildTheme().colorScheme.primary, const Color(0xFF1F6B52));
  });
}

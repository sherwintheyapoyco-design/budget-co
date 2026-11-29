import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, dynamic>;

Iterable<String> _keys(Map<String, dynamic> m) => m.keys.where((k) => !k.startsWith('@'));

void main() {
  final en = _arb('app_en.arb');

  for (final file in ['app_fil.arb', 'app_en_PH.arb']) {
    test('$file has every English line, and no extra ones', () {
      final other = _arb(file);
      expect(_keys(other).toSet(), _keys(en).toSet());
      for (final k in _keys(other)) {
        expect((other[k] as String).trim(), isNotEmpty, reason: '$file: $k is empty');
      }
    });

    test('$file keeps every {placeholder}', () {
      final other = _arb(file);
      final ph = RegExp(r'\{(\w+)\}');
      for (final k in _keys(en)) {
        final want = ph.allMatches(en[k] as String).map((m) => m[1]).toSet();
        final got = ph.allMatches(other[k] as String).map((m) => m[1]).toSet();
        expect(got, want, reason: '$file: $k');
      }
    });
  }

  test('Taglish is its own file, not a copy of English or Filipino', () {
    final fil = _arb('app_fil.arb');
    final tag = _arb('app_en_PH.arb');
    final sentences = _keys(en).where((k) => (en[k] as String).split(' ').length > 4).toList();
    final sameAsEnglish = sentences.where((k) => tag[k] == en[k]).length;
    final sameAsFilipino = sentences.where((k) => tag[k] == fil[k]).length;
    expect(sameAsEnglish, lessThan(sentences.length ~/ 4));
    expect(sameAsFilipino, lessThan(sentences.length ~/ 4));
  });
}

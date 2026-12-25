// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'dart:convert';

import 'package:gg_json/gg_json.dart';
import 'package:test/test.dart';

void main() {
  group('jsonKindOf(value)', () {
    test('tells the kinds of JSON apart', () {
      for (final (value, kind) in <(Object?, JsonKind)>[
        (null, JsonKind.none),
        (true, JsonKind.boolean),
        (1, JsonKind.number),
        (1.5, JsonKind.number),
        ('1', JsonKind.string),
        (<int>[1], JsonKind.list),
        (<dynamic>[1], JsonKind.list),
        (<String, int>{'a': 1}, JsonKind.map),
        (<String, dynamic>{'a': 1}, JsonKind.map),
      ]) {
        expect(jsonKindOf(value), kind, reason: '${value.runtimeType}');
      }
    });

    test('gives literals and decoded values the same kind', () {
      final literal = {
        'a': [1, 2],
        'b': {'c': 1},
      };
      final decoded = jsonDecode(jsonEncode(literal)) as Json;
      for (final key in literal.keys) {
        expect(
          decoded[key].runtimeType,
          isNot(literal[key].runtimeType),
          reason: key,
        );
        expect(jsonKindOf(decoded[key]), jsonKindOf(literal[key]));
      }
    });

    test('calls everything else other', () {
      expect(jsonKindOf(DateTime(2026)), JsonKind.other);
      expect(jsonKindOf(<int, int>{1: 1}), JsonKind.other);
      expect(jsonKindOf({1, 2}), JsonKind.other);
    });
  });
}

// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

import 'package:gg_json/gg_json.dart';
import 'package:test/test.dart';

void main() {
  final messages = <String>[];

  setUp(() {
    messages.clear();
  });

  group('JsonGetSetRemove', () {
    group('json.set(json, path, value)', () {
      group('creates missing path elements', () {
        group('with an empty base object', () {
          test('with leading /', () {
            final json = <String, dynamic>{};

            json.set('/a/b/c', 1, extend: true);
            expect(json, {
              'a': {
                'b': {'c': 1},
              },
            });
          });

          test('with leading ./', () {
            final json = <String, dynamic>{};

            json.set('./a/b/c', 1, extend: true);
            expect(json, {
              'a': {
                'b': {'c': 1},
              },
            });
          });

          test('with no leading sign', () {
            final json = <String, dynamic>{};

            json.set('a/b/c', 1, extend: true);
            expect(json, {
              'a': {
                'b': {'c': 1},
              },
            });
          });
        });

        test('with an pure map object', () {
          final json = {
            'a': {
              'b': {'c': 1},
            },
          };
          json.set('a/b/d', 2, extend: true);
          expect(
            json,
            deepCopy({
              'a': {
                'b': {'c': 1, 'd': 2},
              },
            }),
          );
        });

        test('with an array object', () {
          final json = deepCopy({
            'a': {
              'b': {'c': 1, 'd': 2},
            },
          });

          json.set('d/e', [
            [1, 2],
            [3, 4],
            {'f': 5},
          ], extend: true);
          expect(json, {
            'a': {
              'b': {'c': 1, 'd': 2},
            },
            'd': {
              'e': [
                [1, 2],
                [3, 4],
                {'f': 5},
              ],
            },
          });
        });

        test('with an index exceeding the current length', () {
          final json = <String, dynamic>{
            'e': [
              [10, 20],
              [30, 40],
              [50, 60],
            ],
          };

          json.set<int>('e[3][2]', 66, extend: true);
          expect(json, {
            'e': [
              [10, 20],
              [30, 40],
              [50, 60],
              [null, null, 66],
            ],
          });
        });

        test(
          'throws when an existing array item is null and extend is false',
          () {
            final json = <String, dynamic>{
              'e': [1, null, 3],
            };

            var message = <String>[];
            try {
              json.set<int>('e[1]', 5);
            } catch (e) {
              message = ((e as dynamic).message as String).split('\n');
            }

            expect(message.first, 'Path segment "e" of "e[1]" does not exist.');
          },
        );

        test('grows a nested array at a non-first index while descending', () {
          // Note: the lists must be declared List<dynamic> here. A typed
          // literal like `[[10, 20]]` (inferred List<List<int>>) hits an
          // unrelated, pre-existing bug where growing the inner array
          // throws a type error when assigning the grown List<dynamic>
          // back into the more specifically typed parent slot.
          final json = <String, dynamic>{
            'e': <dynamic>[
              <dynamic>[10, 20],
            ],
          };

          json.set<int>('e[0][5]/y', 5, extend: true);

          expect(json, {
            'e': [
              [
                10,
                20,
                null,
                null,
                null,
                {'y': 5},
              ],
            ],
          });
        });

        test('grows an array at its first index while descending into it', () {
          final json = <String, dynamic>{
            'x': {'e': <dynamic>[]},
          };

          json.set<int>('x/e[2]/y', 5, extend: true);

          expect(json, {
            'x': {
              'e': [
                null,
                null,
                {'y': 5},
              ],
            },
          });
        });

        test(
          'throws when descending into a null array item without extend',
          () {
            final json = <String, dynamic>{
              'x': {
                'e': <dynamic>[null, 2],
              },
            };

            var message = <String>[];
            try {
              json.set<int>('x/e[0]/y', 5);
            } catch (e) {
              message = ((e as dynamic).message as String).split('\n');
            }

            expect(
              message.first,
              'Path segment "e" of "x/e[0]/y" does not exist.',
            );
          },
        );

        test(
          'creates an intermediate nested array at a multi-index segment',
          () {
            final json = <String, dynamic>{
              'x': {
                'e': <dynamic>[null, 2],
              },
            };

            json.set<int>('x/e[0][1]/y', 5, extend: true);

            expect(json, {
              'x': {
                'e': [
                  [
                    null,
                    {'y': 5},
                  ],
                  2,
                ],
              },
            });
          },
        );

        test('throws when an array segment key does not exist and extend '
            'is false', () {
          final json = <String, dynamic>{'a': 1};

          var message = <String>[];
          try {
            json.set<int>('e[0]/y', 5);
          } catch (e) {
            message = ((e as dynamic).message as String).split('\n');
          }

          expect(message.first, 'Path segment "e" of "e[0]/y" does not exist.');
        });

        test('creates an array segment key that does not exist when extend '
            'is true', () {
          final json = <String, dynamic>{'a': 1};

          json.set<int>('e[0]/y', 5, extend: true);

          expect(json, {
            'a': 1,
            'e': [
              {'y': 5},
            ],
          });
        });
      });

      test('throws when an existing value is not of type T', () {
        final json = <String, dynamic>{
          'a': {'b': 1},
        };

        var message = '';
        try {
          json.set<String>('a/b', '2');
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Cannot write key "b": int != String.');
      });

      group('compares the kind of a value, not its type:', () {
        final literalList = <Map<String, Object>>[
          {'x': 1},
        ];
        final decodedList = <dynamic>[
          <String, dynamic>{'x': 2},
        ];
        final literalMap = <String, int>{'x': 1};
        final decodedMap = <String, dynamic>{'x': 'two'};

        test('any list replaces a list, any map a map', () {
          for (final (existing, value) in <(Object, Object)>[
            (literalList, decodedList),
            (decodedList, literalList),
            (literalMap, decodedMap),
            (decodedMap, literalMap),
          ]) {
            // As a value, within a map and within a list
            final json = <String, dynamic>{
              'v': existing,
              'm': <String, dynamic>{'v': existing},
              'l': <dynamic>[existing],
            };
            for (final path in ['v', 'm/v', 'l[0]']) {
              json.set<Object>(path, value);
              expect(json.get<Object>(path), same(value), reason: path);
            }
          }
        });

        test('throws when the kinds differ', () {
          for (final (existing, value, message) in <(Object, Object, String)>[
            (1, 'x', 'int != String'),
            ('x', 1, 'String != int'),
            (true, 1, 'bool != int'),
            (<int>[1], <String, int>{}, 'List<int> != '),
            (<String, int>{}, <int>[1], ' != List<int>'),
          ]) {
            for (final (path, key) in [('b', 'b'), ('l[0]', 'l')]) {
              final json = <String, dynamic>{
                'b': existing,
                'l': <dynamic>[existing],
              };
              expect(
                () => json.set<Object>(path, value),
                throwsA(
                  isA<Exception>().having(
                    (e) => '$e',
                    'message',
                    allOf(
                      contains('Cannot write key "$key": '),
                      contains(message),
                    ),
                  ),
                ),
                reason: '$path $message',
              );
              expect(json.get<Object>(path), same(existing));
            }
          }
        });

        test('what JSON does not know needs the same type', () {
          final json = <String, dynamic>{'d': DateTime(2026)};
          json.set<Object>('d', DateTime(2027));
          expect(json['d'], DateTime(2027));
          expect(
            () => json.set<Object>('d', Duration.zero),
            throwsA(isA<Exception>()),
          );
          expect(
            () => json.set<Object>('d', <int>[]),
            throwsA(isA<Exception>()),
          );
        });
      });

      test('throws not when an existing value has int and new has double', () {
        final json = <String, dynamic>{
          'a': <String, dynamic>{'b': 1},
        };

        json.set<double>('a/b', 2.0);
      });

      test('throws, when array is accessed without index', () {
        final json = <String, dynamic>{'e': 5};

        var message = '';
        try {
          json.set<int>('e/a', 70);
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Segment "e" is of type "int". Map expected.');
      });

      test('throws, when index is given for a non-array', () {
        final json = <String, dynamic>{
          'a': {'b': 1},
        };

        var message = '';
        try {
          json.set<int>('a[0]', 2);
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Segment "a[0]" is not a list item.');
      });

      test('throws when the path does not exist', () {
        final json = <String, dynamic>{
          'a': {'b': 1},
        };

        var message = <String>[];
        try {
          json.set<int>('a/c', 2);
        } catch (e) {
          message = ((e as dynamic).message as String).split('\n');
        }

        expect(message, [
          'Path segment "c" of "a/c" does not exist.',
          '',
          'Available paths:',
          '  - .',
          '  - ./a',
          '  - ./a/b',
        ]);
      });

      test('throws when an intermediate path segment does not exist', () {
        final json = <String, dynamic>{
          'a': {'b': 1},
        };

        var message = <String>[];
        try {
          json.set<int>('a/x/y', 2);
        } catch (e) {
          message = ((e as dynamic).message as String).split('\n');
        }

        expect(message, [
          'Path segment "x" of "a/x/y" does not exist.',
          '',
          'Available paths:',
          '  - .',
          '  - ./a',
          '  - ./a/b',
        ]);
      });

      test('updates existing path elements', () {
        final json = <String, dynamic>{
          'a': {
            'b': {'c': 1},
          },
        };

        json.set<int>('a/b/c', 2);
        expect(json, {
          'a': {
            'b': {'c': 2},
          },
        });
      });

      group('updates array values', () {
        test('with a single index', () {
          final json = <String, dynamic>{
            'e': [1, 2, 3],
          };

          json.set<int>('e[1]', 20);
          expect(json, {
            'e': [1, 20, 3],
          });
        });

        test('throws when the new item has a different type', () {
          final json = <String, dynamic>{
            'e': [1, 2, 3],
          };

          var message = '';
          try {
            json.set<String>('e[1]', 'x');
          } catch (e) {
            message = (e as dynamic).message.toString();
          }

          expect(message, 'Cannot write key "e": int != String.');
        });

        test('set last item of an arry', () {
          final json = <String, dynamic>{
            'e': {
              'f': [1, 2, 3],
            },
          };

          json.set<int>('e/f[2]', 30);
          expect(json, {
            'e': {
              'f': [1, 2, 30],
            },
          });
        });

        test('with a nested index', () {
          final json = <String, dynamic>{
            'e': [
              [10, 20],
              [30, 40],
              [50, 60],
            ],
          };

          json.set<int>('e[1][1]', 55);
          expect(json, {
            'e': [
              [10, 20],
              [30, 55],
              [50, 60],
            ],
          });
        });

        test('with three fold nested index', () {
          final json = <String, dynamic>{
            'e': [
              [
                [100, 200],
                [300, 400],
              ],
              [
                [500, 600],
                [700, 800],
              ],
            ],
          };

          json.set<int>('e[1][0][1]', 650);
          expect(json, {
            'e': [
              [
                [100, 200],
                [300, 400],
              ],
              [
                [500, 650],
                [700, 800],
              ],
            ],
          });
        });

        test('with deeper arrays', () {
          final json = {
            'a': [
              [
                [
                  {
                    'b': [1, 2, 3],
                  },
                ],
              ],
            ],
          };

          json.set<int>('a[0][0][0]/b[1]', 20);
          expect(json.get<int>('a[0][0][0]/b[1]'), 20);
          expect(json.get<int>('/a[0][0][0]/b[1]'), 20);
          expect(json.get<int>('./a[0][0][0]/b[1]'), 20);
        });
      });

      test('updates the complete object if path is empty', () {
        final json = <String, dynamic>{'a': 1, 'b': 2};

        json.set<Json>('', {'x': 10, 'y': 20});
        expect(json, {'x': 10, 'y': 20});
      });
    });

    group('json.getOrNull(json, path)', () {
      test('returns null for non-existing path', () {
        final json = <String, dynamic>{
          'a': 1,
          'b': {'c': 3},
        };

        final val = json.getOrNull<int>('b/d');
        expect(val, isNull);
      });

      test('throws for non-existing path when throwWhenNotFound is true', () {
        final json = <String, dynamic>{
          'a': 1,
          'b': {'c': 3},
        };

        var message = <String>[];
        try {
          json.getOrNull<int>('b/d', throwWhenNotFound: true);
        } catch (e) {
          message = ((e as dynamic).message as String).split('\n');
        }

        expect(message, [
          'Value at path "b/d" not found.',
          '',
          'Available paths:',
          '  - .',
          '  - ./a',
          '  - ./b',
          '  - ./b/c',
        ]);
      });
    });

    group('json.get(json, path)', () {
      test('read the object itself using /', () {
        final json = <String, dynamic>{
          'a': 1,
          'b': {'c': 2},
        };

        final val = json.get<Json>('/');
        expect(val, {
          'a': 1,
          'b': {'c': 2},
        });
      });

      group('allows to read values', () {
        test('with existing path', () {
          final json = <String, dynamic>{
            'a': 1,
            'b': {
              'c': 2,
              'd': {'e': 3},
            },
          };

          expect(json.get<int>('a'), 1);
          expect(json.get<Json>('b'), {
            'c': 2,
            'd': {'e': 3},
          });
          expect(json.get<int>('b/c'), 2);
          expect(json.get<int>('b/d/e'), 3);
        });
      });

      group('allows to read from arrays', () {
        test('with single index', () {
          final json = <String, dynamic>{
            'e': [1, 2, 3],
          };
          expect(json.get<int>('e[0]'), 1);
          expect(json.get<int>('e[1]'), 2);
          expect(json.get<int>('e[2]'), 3);
          expect(json.getOrNull<int>('e[3]'), isNull);
        });
        test('with multi indices', () {
          final json = <String, dynamic>{
            'e': [
              [10, 20],
              [30, 40],
              [50, 60],
            ],
          };
          expect(json.get<int>('e[0][0]'), 10);
          expect(json.get<int>('e[0][1]'), 20);
          expect(json.get<int>('e[1][0]'), 30);
          expect(json.get<int>('e[1][1]'), 40);
          expect(json.get<int>('e[2][0]'), 50);
          expect(json.get<int>('e[2][1]'), 60);
          expect(json.getOrNull<int>('e[3][0]'), isNull);
          expect(json.getOrNull<int>('e[0][2]'), isNull);
        });
      });

      test('throws when path is not found', () {
        final json = <String, dynamic>{
          'a': 1,
          'b': {'c': 3},
        };

        var message = <String>[];
        try {
          json.get<int>('b/d');
        } catch (e) {
          message = ((e as dynamic).message as String).split('\n');
        }

        expect(message, [
          'Value at path "b/d" not found.',
          '',
          'Available paths:',
          '  - .',
          '  - ./a',
          '  - ./b',
          '  - ./b/c',
        ]);
      });

      test('throws when value is of unexpected type', () {
        final json = <String, dynamic>{
          'a': 1,
          'b': {'c': '3'},
        };

        var message = '';
        try {
          json.get<int>('b/c');
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Cannot get key "c": String != int.');
      });

      test('throws when an array is not accessed with an index', () {
        final json = <String, dynamic>{
          'e': [1, 2, 3],
        };

        var message = '';
        try {
          json.get<int>('e/a');
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Segment "e" is not a Map.');
      });

      test('throws when a non-array is accessed with an index', () {
        final json = <String, dynamic>{
          'a': {'b': 1},
        };

        var message = '';
        try {
          json.get<int>('a[0]');
        } catch (e) {
          message = (e as dynamic).message.toString();
        }

        expect(message, 'Segment "a" is not a list item.');
      });
    });

    group('removeValue(json, path)', () {
      group('removes the value from json', () {
        test('- with an existing value', () {
          final json = <String, dynamic>{
            'a': {'b': 1},
          };

          json.removeValue('/a/b');
          expect(json, {'a': <String, dynamic>{}});
        });

        test('- with a non-existing value', () {
          final json = <String, dynamic>{
            'a': {'b': 1},
          };
          json.removeValue('/a/c');
          expect(json, {
            'a': {'b': 1},
          });
        });

        test('- with a non-existing intermediate path segment', () {
          final json = <String, dynamic>{
            'a': {'b': 1},
          };
          json.removeValue('/x/y');
          expect(json, {
            'a': {'b': 1},
          });
        });

        test('- clears its path cache once the entry limit is reached', () {
          final json = <String, dynamic>{'a': 1};
          for (var i = 0; i < 5000; i++) {
            json.removeValue('missing$i');
          }
          expect(json, {'a': 1});

          // The cache still resolves paths correctly after clearing.
          json.removeValue('a');
          expect(json, <String, dynamic>{});
        });
      });
    });
  });
}

const prettyPrintResult = '''
{
  "a": {
    "b": 1,
    "c": 2
  }
}''';

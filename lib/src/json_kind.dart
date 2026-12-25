// @license
// Copyright (c) ggsuite
//
// Use of this source code is governed by terms that can be
// found in the LICENSE file in the root of this package.

// #############################################################################
/// The kinds of values a JSON document is made of
enum JsonKind {
  /// The value is null
  none,

  /// A bool
  boolean,

  /// An int or a double
  number,

  /// A text
  string,

  /// A list, whatever the static type of its items is
  list,

  /// A map with texts as keys, whatever the static type of its values is
  map,

  /// Everything JSON does not know, e.g. a `DateTime` or a map with numbers
  /// as keys
  other,
}

// .............................................................................
/// Returns the kind of [value].
///
/// The items of a list and the values of a map are not looked at: a list of
/// dates is a [JsonKind.list].
JsonKind jsonKindOf(Object? value) => switch (value) {
  null => JsonKind.none,
  String() => JsonKind.string,
  num() => JsonKind.number,
  bool() => JsonKind.boolean,
  Map<String, dynamic>() => JsonKind.map,
  List<dynamic>() => JsonKind.list,
  _ => JsonKind.other,
};

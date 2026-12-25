<!--
@license
Copyright (c) ggsuite

Use of this source code is governed by terms that can be
found in the LICENSE file in the root of this package.
-->

# Replace a value by one of the same kind

## Motivation

- `set` protects a document from a slip: a text does not replace a number. It
  did so by comparing the runtime types of the old and the new value
- For lists and maps that is too strict. `[1, 2]` written in code is a
  `List<int>`, the same list from `jsonDecode` a `List<dynamic>`. In JSON both
  are a list, but one could not replace the other
- Callers had to know this and convert their values, or remove the old value
  before each write

## Strategy

- Compare what JSON knows: null, bool, number, text, list and map
- Keep the protection. What differs in JSON is refused as before, with the same
  message
- Refuse nothing that was taken before

## jsonKindOf

```dart
jsonKindOf(<int>[1]); // JsonKind.list
jsonKindOf(jsonDecode('[1]')); // JsonKind.list
jsonKindOf(1) == jsonKindOf(1.5); // true, both are numbers
jsonKindOf(DateTime(2026)); // JsonKind.other
```

- The names are those of JSON: `none`, `boolean`, `number`, `string`, `list`
  and `map`
- `other` is everything JSON does not know, such as a date or a map with
  numbers as keys
- Only the value itself is looked at, not the items of a list

## set

```dart
final json = <String, dynamic>{
  'days': [1, 2],
};
json.set<Object>('days', jsonDecode('[3]')); // Threw before
json.set<Object>('days', 'monday'); // Throws, as before
```

- The rule is the same for a value in a map and for an item of a list
- Two values of kind `other` still need the same type. Otherwise a date could
  replace any other object
- The common case, two values of the same type, is decided by one comparison

## What changes for callers

- Code that relied on the exception for lists or maps of another static type no
  longer gets it
- Reading stays strict. `get<List<int>>` throws for a decoded list, because its
  items are not known to be numbers

## Open Points

- Dart itself keeps the static type of a container. A map literal such as
  `{'days': [1, 2]}` is a `Map<String, List<int>>`, and writing a decoded list
  into it throws a `TypeError`. Declare it as `Map<String, dynamic>`, or decode
  or deep copy the document first

typedef NonEncodableObjectNormalizer = Object? Function(Object? a, Object? b);

abstract final class ObjectModifier {
  static List _mergeLists(
    List b,
    List a,
    NonEncodableObjectNormalizer? normalizer,
  ) {
    if (a.isEmpty) return b;
    if (b.isEmpty) return a;

    final aFirst = a.first;
    final bFirst = b.first;

    if (a.every((e) => e.runtimeType == aFirst.runtimeType) &&
        b.every((e) => e.runtimeType == bFirst.runtimeType) &&
        (aFirst is String || aFirst is num || aFirst is bool)) {
      return {...b, ...a}.toList();
    }

    if (aFirst is! Map || bFirst is! Map) return a;

    final allKeys = {...bFirst.keys, ...aFirst.keys}.toList();

    final possibleKeys = allKeys.where((k) {
      final bHasUnique = b.map((e) => e[k]).toSet().length == b.length;
      final aHasValues = a.any((e) => e[k] != null);
      return bHasUnique && aHasValues;
    }).toList();

    final id = possibleKeys.isNotEmpty ? possibleKeys.first : null;
    if (id == null) return a;

    final map = {for (var e in b) e[id]: Map.from(e)};
    for (var e in a) {
      final key = e[id];
      map[key] = _n(e, map[key] ?? {}, normalizer);
    }

    return map.values.toList();
  }

  static dynamic _n(
    dynamic a,
    dynamic b,
    NonEncodableObjectNormalizer? normalizer,
  ) {
    if (b == null) return a;
    if (a == null) return b;
    if (a is num || a is bool || a is String) return a;
    if (a is Map && b is Map) {
      final x = {...b.keys, ...a.keys}.map((k) {
        final value = _n(a[k] ?? b[k], b[k], normalizer);
        if (value == null) return null;
        return MapEntry(k, value);
      }).whereType<MapEntry>();
      return Map.fromEntries(x);
    }

    if (a is List && b is List) {
      return _mergeLists(b, a, normalizer);
    }

    return normalizer?.call(a, b) ?? a;
  }

  static Map mergeMap(
    Map a,
    Map b, [
    NonEncodableObjectNormalizer? normalizer,
  ]) {
    return _n(a, b, normalizer);
  }

  static List mergeList(
    List a,
    List b, [
    NonEncodableObjectNormalizer? normalizer,
  ]) {
    return _n(a, b, normalizer);
  }
}

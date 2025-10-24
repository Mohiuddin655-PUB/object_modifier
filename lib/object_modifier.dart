typedef NonEncodableObjectNormalizer = Object? Function(Object? a, Object? b);

abstract final class ObjectModifier {
  static List _mergeLists(
    List b,
    List a,
    NonEncodableObjectNormalizer? normalizer,
  ) {
    if (b.isEmpty || a.isEmpty || b.first is! Map || a.first is! Map) return a;

    final allKeys = {...(b.first as Map).keys, ...a.first.keys}.toList();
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
    if (a is List && b is List) return _mergeLists(b, a, normalizer);
    return normalizer?.call(a, b);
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

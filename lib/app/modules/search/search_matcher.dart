/// Client-side relevance matching for the search screen.
///
/// Search still runs over data the app has already loaded (there is no
/// search index), but instead of a single "name contains the whole query"
/// check it:
/// * matches every word of the query independently, so "milk amul" finds
///   "Amul Taaza Milk";
/// * also looks at secondary fields (category, description, city...), so a
///   search for "dairy" finds products filed under that category;
/// * ranks results so name-prefix matches come first and matches that only
///   hit a secondary field come last.
class SearchMatcher {
  SearchMatcher._();

  /// Lowercased, whitespace-separated words of [query], blanks dropped.
  static List<String> tokenize(String query) => query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((String t) => t.isNotEmpty)
      .toList();

  /// Relevance rank of one item for [query]; lower is better, null means no
  /// match.
  ///
  /// 0: name starts with the full query
  /// 1: name contains the full query
  /// 2: every query word appears in the name
  /// 3: every query word appears in the name or a secondary field
  static int? score(
    String query, {
    required String? name,
    Iterable<String?> extra = const <String?>[],
  }) {
    final String q = query.trim().toLowerCase();
    final List<String> tokens = tokenize(q);
    if (tokens.isEmpty) return null;

    final String n = (name ?? '').toLowerCase();
    if (n.startsWith(q)) return 0;
    if (n.contains(q)) return 1;
    if (tokens.every(n.contains)) return 2;

    final String haystack = <String?>[name, ...extra]
        .whereType<String>()
        .map((String s) => s.toLowerCase())
        .join(' ');
    if (tokens.every(haystack.contains)) return 3;
    return null;
  }

  /// Items matching [query], best first. Ties keep alphabetical name order
  /// so the list doesn't reshuffle between keystrokes.
  static List<T> rank<T>(
    Iterable<T> items,
    String query, {
    required String? Function(T) name,
    Iterable<String?> Function(T)? extra,
  }) {
    final List<MapEntry<T, int>> scored = <MapEntry<T, int>>[];
    for (final T item in items) {
      final int? s = score(
        query,
        name: name(item),
        extra: extra?.call(item) ?? const <String?>[],
      );
      if (s != null) scored.add(MapEntry<T, int>(item, s));
    }
    scored.sort((MapEntry<T, int> a, MapEntry<T, int> b) {
      final int byScore = a.value.compareTo(b.value);
      if (byScore != 0) return byScore;
      return (name(a.key) ?? '').toLowerCase().compareTo((name(b.key) ?? '').toLowerCase());
    });
    return scored.map((MapEntry<T, int> e) => e.key).toList();
  }
}

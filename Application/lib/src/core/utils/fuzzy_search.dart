int levenshteinDistance(String source, String target) {
  if (source == target) {
    return 0;
  }
  if (source.isEmpty) {
    return target.length;
  }
  if (target.isEmpty) {
    return source.length;
  }

  final previous = List<int>.generate(target.length + 1, (index) => index);
  final current = List<int>.filled(target.length + 1, 0);

  for (var i = 0; i < source.length; i++) {
    current[0] = i + 1;
    for (var j = 0; j < target.length; j++) {
      final cost = source[i] == target[j] ? 0 : 1;
      current[j + 1] = [
        current[j] + 1,
        previous[j + 1] + 1,
        previous[j] + cost,
      ].reduce((a, b) => a < b ? a : b);
    }
    for (var j = 0; j < previous.length; j++) {
      previous[j] = current[j];
    }
  }

  return previous.last;
}

bool fuzzyMatches(String candidate, String query) {
  final normalizedCandidate = candidate.trim().toLowerCase();
  final normalizedQuery = query.trim().toLowerCase();
  if (normalizedQuery.isEmpty) {
    return true;
  }
  if (normalizedCandidate.contains(normalizedQuery)) {
    return true;
  }
  if (normalizedCandidate.split(' ').any((word) {
    return levenshteinDistance(word, normalizedQuery) <= 2;
  })) {
    return true;
  }
  return levenshteinDistance(normalizedCandidate, normalizedQuery) <= 3;
}

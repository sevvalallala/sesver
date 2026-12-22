part of '../main.dart';

bool accepts(int index, List<String> words) =>
    sentences[index].contains(words.join(' '));

/// History is newest first. Alternate revisiting difficult items with
/// new material. A successful retry retires the old mistake.
int nextItem(List attempts, int count) {
  if (attempts.isEmpty) return 0;
  final seen = <int>{};
  for (final a in attempts) {
    final n = (a['index'] as int) % count;
    if (seen.add(n) && attempts.length.isOdd && difficult(a)) {
      return n;
    }
  }
  final last = attempts.first['index'] as int;
  for (int i = 1; i <= count; i++) {
    final n = (last + i) % count;
    if (!seen.contains(n)) return n;
  }
  return seen.last;
}

/// Goals set the baseline. Review difficult items, rotate recent activities
/// and let neglected exercises return after a few days.
List<int> suggestions(Map profile, DateTime now) {
  final history = (profile['history'] as List?) ?? [];
  final chosen = (profile['goals'] as List?) ?? [];
  const links = [
    [0, 1, 4],
    [5, 7, 9, 10],
    [3, 8, 2],
    [6, 11],
    [5, 8, 12, 14],
    [1, 2, 12, 13, 15, 16, 17],
  ];
  double score(int id) {
    final attempts = history.where((a) => a['id'] == id);
    double value = chosen.any((g) => links[g].contains(id)) ? 9 : 0;
    if (profile['audio'] == true && [6, 11].contains(id)) value++;
    if (attempts.isEmpty) return value + 3;
    final a = attempts.first;
    final days = now
        .difference(DateTime.fromMillisecondsSinceEpoch(a['date']))
        .inDays;
    value += days.clamp(0, 6);
    if (a['level'] == profile['level']) value++;
    if (difficult(a)) value += 6;
    if (history.first['id'] == id) value -= 5;
    return value;
  }

  final ids = List.generate(18, (i) => i);
  ids.sort((a, b) {
    final delta = score(b).compareTo(score(a));
    return delta == 0 ? a.compareTo(b) : delta;
  });
  return ids.take(3).toList();
}

bool difficult(Map a) =>
    a['errors'] > 0 ||
    a['hints'] > 0 ||
    (a['comfort'] ?? 5) <= 2 ||
    a['hard'] == true;

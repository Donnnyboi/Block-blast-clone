import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HighScore {
  const HighScore({
    required this.score,
    required this.date,
    required this.mode,
  });

  final int score;
  final DateTime date;
  final String mode;

  Map<String, Object> toJson() => {
        'score': score,
        'date': date.millisecondsSinceEpoch,
        'mode': mode,
      };

  factory HighScore.fromJson(Map<String, dynamic> json) => HighScore(
        score: json['score'] as int,
        date: DateTime.fromMillisecondsSinceEpoch(json['date'] as int),
        mode: json['mode'] as String,
      );
}

class HighScoreStorage {
  static const _key = 'high_scores';

  Future<List<HighScore>> getScores(String mode) async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_key) ?? <String>[];
    return entries
        .map((entry) => HighScore.fromJson(jsonDecode(entry)))
        .where((score) => score.mode == mode && score.score > 0)
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
  }

  Future<void> save(HighScore score) async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_key) ?? <String>[];
    entries.add(jsonEncode(score.toJson()));
    await preferences.setStringList(_key, entries);
  }
}

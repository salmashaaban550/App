import 'dart:convert';
import 'package:http/http.dart' as http;

class Prediction {
  final String homeTeam;
  final String awayTeam;
  final String prediction; // "Home Win" / "Draw" / "Away Win"
  final double homeWin;
  final double draw;
  final double awayWin;

  const Prediction({
    required this.homeTeam,
    required this.awayTeam,
    required this.prediction,
    required this.homeWin,
    required this.draw,
    required this.awayWin,
  });

  factory Prediction.fromJson(Map<String, dynamic> j) {
    final p = j['probabilities'] as Map<String, dynamic>;
    return Prediction(
      homeTeam: j['home_team'] as String,
      awayTeam: j['away_team'] as String,
      prediction: j['prediction'] as String,
      homeWin: (p['home_win'] as num).toDouble(),
      draw: (p['draw'] as num).toDouble(),
      awayWin: (p['away_win'] as num).toDouble(),
    );
  }
}

class ApiService {
  static const _base =
      'https://match-predictor.happysky-f3a546bd.francecentral.azurecontainerapps.io';
  // الـ Container App ممكن ياخد وقت في أول طلب (cold start)
  static const _timeout = Duration(seconds: 40);

  static Future<List<String>> getLeagues() async {
    final r = await http.get(Uri.parse('$_base/leagues')).timeout(_timeout);
    if (r.statusCode != 200) throw Exception('Leagues error ${r.statusCode}');
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return List<String>.from(data['leagues'] as List);
  }

  static Future<List<String>> getTeams(String league) async {
    // replace(queryParameters) بيعمل URL-encode لوحده
    final uri = Uri.parse('$_base/teams').replace(queryParameters: {'league': league});
    final r = await http.get(uri).timeout(_timeout);
    if (r.statusCode != 200) throw Exception('Teams error ${r.statusCode}');
    final data = jsonDecode(r.body) as Map<String, dynamic>;
    return List<String>.from(data['teams'] as List);
  }

  static Future<Prediction> predict({
    required String league,
    required String home,
    required String away,
  }) async {
    final r = await http
        .post(
      Uri.parse('$_base/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'league': league, 'home_team': home, 'away_team': away}),
    )
        .timeout(_timeout);
    if (r.statusCode != 200) throw Exception('Predict error ${r.statusCode}');
    return Prediction.fromJson(jsonDecode(r.body) as Map<String, dynamic>);
  }
}
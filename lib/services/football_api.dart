import 'dart:convert';
import 'package:http/http.dart' as http;

class Player {
  final int id;
  final String name;
  final String? position;
  final String nationality;
  final String? photoUrl; // opsional, kalau nanti mau pakai gambar

  Player({
    required this.id,
    required this.name,
    required this.nationality,
    this.position,
    this.photoUrl,
  });

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      position: json['position'],
      nationality: json['nationality'] ?? '-',
      photoUrl: null, // API tidak menyediakan foto
    );
  }
}

class FootballApi {
  FootballApi(this.apiKey);

  final String apiKey;
  static const String _baseUrl = 'https://api.football-data.org/v4';

  Future<List<Player>> fetchPlayers({int teamId = 65}) async {
    final uri = Uri.parse('$_baseUrl/teams/$teamId');

    final resp = await http.get(uri, headers: {'X-Auth-Token': apiKey});

    if (resp.statusCode != 200) {
      throw Exception('Gagal memuat data (${resp.statusCode}): ${resp.body}');
    }

    final decoded = json.decode(resp.body);
    final squad = decoded['squad'] as List<dynamic>? ?? [];

    return squad.map((e) => Player.fromJson(e)).toList();
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;

class PlayerImageService {
  PlayerImageService._();
  static final PlayerImageService instance = PlayerImageService._();

  final Map<String, String?> _cache = {};

  Future<String?> getImageUrl({
    required String firstName,
    required String lastName,
  }) async {
    final displayName = '$firstName $lastName'.trim();
    if (displayName.isEmpty) return null;
    if (_cache.containsKey(displayName)) return _cache[displayName];

    try {
      // 1) Try direct title query for thumbnail
      final direct = await _fetchWikiThumbByTitle(displayName);
      if (direct != null) {
        _cache[displayName] = direct;
        return direct;
      }

      // 2) Try search API with FOOTBALL bias
      final searched = await _fetchWikiThumbBySearch(
        '$displayName football player',
      );
      if (searched != null) {
        _cache[displayName] = searched;
        return searched;
      }

      // 3) Fallback: generated avatar
      final fallback = _uiAvatar(displayName);
      _cache[displayName] = fallback;
      return fallback;
    } catch (_) {
      final fallback = _uiAvatar(displayName);
      _cache[displayName] = fallback;
      return fallback;
    }
  }

  Future<String?> _fetchWikiThumbByTitle(String title) async {
    final uri = Uri.parse('https://en.wikipedia.org/w/api.php').replace(
      queryParameters: {
        'action': 'query',
        'prop': 'pageimages',
        'format': 'json',
        'piprop': 'thumbnail',
        'pithumbsize': '128',
        'titles': title,
        'origin': '*',
      },
    );

    final resp = await http.get(uri, headers: {'Accept': 'application/json'});
    if (resp.statusCode != 200) return null;

    final data = json.decode(resp.body) as Map<String, dynamic>;
    final pages = (data['query']?['pages']) as Map<String, dynamic>?;

    if (pages == null) return null;

    for (final entry in pages.values) {
      final map = entry as Map<String, dynamic>;
      final source = map['thumbnail']?['source'] as String?;
      if (source != null && source.isNotEmpty) return source;
    }
    return null;
  }

  Future<String?> _fetchWikiThumbBySearch(String query) async {
    final searchUri = Uri.parse('https://en.wikipedia.org/w/api.php').replace(
      queryParameters: {
        'action': 'query',
        'list': 'search',
        'format': 'json',
        'srsearch': query,
        'srlimit': '1',
        'origin': '*',
      },
    );

    final sResp = await http.get(
      searchUri,
      headers: {'Accept': 'application/json'},
    );
    if (sResp.statusCode != 200) return null;

    final sData = json.decode(sResp.body);
    final results = sData['query']?['search'] as List<dynamic>?;

    if (results == null || results.isEmpty) return null;

    final title = results.first['title'];
    if (title == null || title.isEmpty) return null;

    return _fetchWikiThumbByTitle(title);
  }

  String _uiAvatar(String name) {
    final encoded = Uri.encodeComponent(name);
    return 'https://ui-avatars.com/api/?name=$encoded&size=128&background=1E88E5&color=FFFFFF&bold=true&format=png';
  }
}

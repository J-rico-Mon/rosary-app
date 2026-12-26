import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../content/content.dart';

/// Where the latest prayers, mysteries and translations live: this repo's
/// assets/content folder on GitHub. Editing those files there (and raising
/// "version" in manifest.json) updates every phone, no app update needed.
const contentBaseUrl =
    'https://raw.githubusercontent.com/J-rico-Mon/rosary-app/flutter/assets/content';

/// Keeps downloaded content on the phone so it still works offline.
class ContentUpdates {
  ContentUpdates(this._prefs, {http.Client? client, this.baseUrl = contentBaseUrl})
      : _client = client ?? http.Client();

  final SharedPreferences _prefs;
  final http.Client _client;
  final String baseUrl;

  static const _files = ['prayers', 'mysteries', 'ui'];
  static const _timeout = Duration(seconds: 10);

  String _key(String language, String part) => 'content.$language.$part';

  /// The newest content the phone has for [language]: the downloaded copy if
  /// it is newer than what shipped with the app and still checks out,
  /// otherwise the built-in content.
  Future<ContentPack> best(String language) async {
    final bundled = await ContentPack.load(language);
    final saved = _saved(language);
    return saved != null && saved.version > bundled.version ? saved : bundled;
  }

  ContentPack? _saved(String language) {
    final version = _prefs.getInt(_key(language, 'version'));
    final texts = [for (final f in _files) _prefs.getString(_key(language, f))];
    if (version == null || texts.any((t) => t == null)) return null;
    return ContentPack.tryParse(language, texts[0]!, texts[1]!, texts[2]!, version: version);
  }

  /// Checks online for content newer than [current]. Returns the new pack,
  /// already saved on the phone, or null if there is nothing new, no
  /// internet, or the online files have a problem.
  Future<ContentPack?> check(ContentPack current) async {
    try {
      final manifest = jsonDecode(await _get('manifest.json')) as Map<String, dynamic>;
      final version = (manifest['version'] as num?)?.toInt() ?? 0;
      final schema = (manifest['schema'] as num?)?.toInt() ?? 1;
      // Content made for a newer app: keep what we have until the app is updated.
      if (schema > supportedContentSchema || version <= current.version) return null;

      final language = current.language;
      final texts = [for (final f in _files) await _get('$language/$f.json')];
      final pack = ContentPack.tryParse(language, texts[0], texts[1], texts[2], version: version);
      if (pack == null) return null;

      for (var i = 0; i < _files.length; i++) {
        await _prefs.setString(_key(language, _files[i]), texts[i]);
      }
      // Version last, so a half-saved download is never used.
      await _prefs.setInt(_key(language, 'version'), version);
      return pack;
    } catch (_) {
      return null;
    }
  }

  Future<String> _get(String path) async {
    // The query string skips stale caches between the phone and GitHub.
    final uri = Uri.parse('$baseUrl/$path?t=${DateTime.now().millisecondsSinceEpoch ~/ 60000}');
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) throw http.ClientException('HTTP ${response.statusCode}', uri);
    return utf8.decode(response.bodyBytes);
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rosary_app/content/content.dart';
import 'package:rosary_app/data/content_updates.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Serves the repo's own content files as if they were online, with a
/// manifest and optional changes for each test.
MockClient fakeServer({required int version, int schema = 1, String? brokenFile}) {
  return MockClient((request) async {
    final path = request.url.path.split('/assets/content/').last;
    if (path == 'manifest.json') {
      return http.Response(jsonEncode({'schema': schema, 'version': version}), 200);
    }
    if (path == brokenFile) return http.Response('{"oops": ', 200);
    final file = File('assets/content/$path');
    if (!file.existsSync()) return http.Response('not found', 404);
    return http.Response.bytes(file.readAsBytesSync(), 200);
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the built-in manifest has a schema this app supports', () {
    final manifest =
        jsonDecode(File('assets/content/manifest.json').readAsStringSync()) as Map<String, dynamic>;
    expect(manifest['schema'], lessThanOrEqualTo(supportedContentSchema));
    expect(manifest['version'], isA<int>());
  });

  test('newer content online is downloaded, saved and used next time', () async {
    final prefs = await SharedPreferences.getInstance();
    final bundled = await ContentUpdates(prefs).best('fil');

    final updates = ContentUpdates(prefs, client: fakeServer(version: bundled.version + 1));
    final fresh = await updates.check(bundled);
    expect(fresh, isNotNull);
    expect(fresh!.version, bundled.version + 1);
    expect(fresh.language, 'fil');

    // Offline afterwards: the saved copy is still used.
    final offline = ContentUpdates(prefs, client: MockClient((_) async => throw const SocketException('offline')));
    expect((await offline.best('fil')).version, bundled.version + 1);
    expect(await offline.check(fresh), isNull);
  });

  test('nothing happens when the online version is not newer', () async {
    final prefs = await SharedPreferences.getInstance();
    final bundled = await ContentUpdates(prefs).best('en');
    final updates = ContentUpdates(prefs, client: fakeServer(version: bundled.version));
    expect(await updates.check(bundled), isNull);
  });

  test('content for a newer app is left alone', () async {
    final prefs = await SharedPreferences.getInstance();
    final bundled = await ContentUpdates(prefs).best('en');
    final updates = ContentUpdates(prefs,
        client: fakeServer(version: bundled.version + 1, schema: supportedContentSchema + 1));
    expect(await updates.check(bundled), isNull);
  });

  test('a broken file online is ignored and nothing is saved', () async {
    final prefs = await SharedPreferences.getInstance();
    final bundled = await ContentUpdates(prefs).best('en');
    final updates = ContentUpdates(prefs,
        client: fakeServer(version: bundled.version + 1, brokenFile: 'en/ui.json'));
    expect(await updates.check(bundled), isNull);
    expect((await ContentUpdates(prefs).best('en')).version, bundled.version);
  });

  test('a file missing something the app needs is rejected', () {
    final ui = jsonDecode(File('assets/content/en/ui.json').readAsStringSync()) as Map<String, dynamic>
      ..remove('start');
    final pack = ContentPack.tryParse(
      'en',
      File('assets/content/en/prayers.json').readAsStringSync(),
      File('assets/content/en/mysteries.json').readAsStringSync(),
      jsonEncode(ui),
    );
    expect(pack, isNull);
  });
}

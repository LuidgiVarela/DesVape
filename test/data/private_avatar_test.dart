import 'dart:convert';
import 'dart:io';

import 'package:desvape/features/profile/data/supabase_profile_remote.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('avatar reads use the authenticated function and never fall back to Storage', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'fixture',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(client.dispose);
    final reads = <String>[];
    var path = 'A/123.png';
    var denied = false;
    server.listen((request) async {
      await request.drain<void>();
      final response = request.response;
      response.headers.contentType = ContentType.json;
      switch (request.uri.path) {
        case '/auth/v1/token':
          response.write(
            jsonEncode({
              'access_token': 'first',
              'refresh_token': 'refresh',
              'token_type': 'bearer',
              'user': {
                'id': 'A',
                'aud': 'authenticated',
                'created_at': '2026-01-01',
              },
            }),
          );
        case '/rest/v1/profiles':
          response.write(
            jsonEncode([
              {'display_name': 'Ana', 'avatar_path': path},
            ]),
          );
        case '/functions/v1/private-avatar':
          reads.add(
            '${request.method} ${request.headers.value("authorization")} ${request.headers.value("x-avatar-path")}',
          );
          if (denied) {
            response.statusCode = 401;
            response.write('{}');
          } else {
            response.headers.contentType = ContentType.binary;
            response.add([1, 2, 3]);
          }
        default:
          reads.add('unexpected endpoint');
          response.statusCode = 404;
          response.write('{}');
      }
      await response.close();
    });
    await client.auth.signInWithPassword(
      email: 'qa@example.com',
      password: 'fixture',
    );
    final remote = SupabaseProfileRemote(client, 'A');
    expect((await remote.fetch()).photo, [1, 2, 3]);
    denied = true;
    await expectLater(remote.fetch(), throwsA(isA<FunctionException>()));
    path = 'B/123.png';
    expect((await remote.fetch()).photo, isNull);
    expect(reads, [
      'POST Bearer first A/123.png',
      'POST Bearer first A/123.png',
    ]);
  });
}

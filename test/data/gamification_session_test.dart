import 'dart:convert';
import 'dart:io';

import 'package:desvape/features/gamification/data/gamification_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('expired access token is renewed before the wallet request', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'fixture',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(client.dispose);
    final grants = <String>[];
    String? authorization;
    server.listen((request) async {
      await request.drain<void>();
      final grant = request.uri.queryParameters['grant_type'];
      request.response.headers.contentType = ContentType.json;
      if (grant != null) {
        grants.add(grant);
        request.response.write(
          jsonEncode({
            'access_token': grant == 'password' ? 'first' : 'renewed',
            'refresh_token': 'refresh',
            'token_type': 'bearer',
            'user': {
              'id': 'A',
              'aud': 'authenticated',
              'created_at': '2026-01-01',
            },
          }),
        );
      } else {
        authorization = request.headers.value('authorization');
        request.response.write('{}');
      }
      await request.response.close();
    });
    await client.auth.signInWithPassword(
      email: 'qa@example.com',
      password: 'fixture',
    );
    client.auth.currentSession!.expiresAt = 1;
    await supabaseRpc(client, 'A')('gamification_sync', {});
    expect(grants, ['password', 'refresh_token']);
    expect(authorization, 'Bearer renewed');
  });
}

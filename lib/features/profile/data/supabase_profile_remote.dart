import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/account_profile.dart';

class SupabaseProfileRemote implements ProfileRemote {
  SupabaseProfileRemote(this.client, this.owner);
  final SupabaseClient client;
  final String owner;
  void _checkOwner() {
    if (client.auth.currentUser?.id != owner) {
      throw StateError('Account changed');
    }
  }

  Future<void> _ensureRow() async {
    _checkOwner();
    await client
        .from('profiles')
        .upsert({'id': owner}, onConflict: 'id', ignoreDuplicates: true);
  }

  @override
  Future<AccountProfile> fetch() async {
    _checkOwner();
    final row = await client
        .from('profiles')
        .select('display_name, avatar_path')
        .eq('id', owner)
        .maybeSingle();
    _checkOwner();
    final metadata = client.auth.currentUser?.userMetadata;
    final suggested = metadata?['full_name'] ?? metadata?['name'];
    final fallbackName = suggested is String ? suggested.trim() : '';
    if (row == null) return AccountProfile(name: fallbackName);
    final path = row['avatar_path'] as String?;
    Uint8List? photo;
    if (path != null && path.startsWith('$owner/')) {
      _checkOwner();
      final response = await client.functions.invoke(
        'private-avatar',
        headers: {'X-Avatar-Path': path},
      );
      final bytes = response.data;
      if (response.status != 200 ||
          bytes is! Uint8List ||
          bytes.isEmpty ||
          bytes.length > 2 * 1024 * 1024) {
        throw StateError('Invalid private avatar response');
      }
      photo = bytes;
    }
    _checkOwner();
    return AccountProfile(
      name: (row['display_name'] as String? ?? '').isNotEmpty
          ? row['display_name'] as String
          : fallbackName,
      avatarPath: path,
      photo: photo,
    );
  }

  @override
  Future<void> saveName(String name) async {
    await _ensureRow();
    _checkOwner();
    await client
        .from('profiles')
        .update({'display_name': name})
        .eq('id', owner)
        .select('id')
        .single();
  }

  @override
  Future<String> uploadPhoto(Uint8List bytes) async {
    await _ensureRow();
    _checkOwner();
    final previous = await client
        .from('profiles')
        .select('avatar_path')
        .eq('id', owner)
        .maybeSingle();
    final path = '$owner/${DateTime.now().microsecondsSinceEpoch}.png';
    _checkOwner();
    await client.storage
        .from('avatars')
        .uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(
            contentType: 'image/png',
            cacheControl: '0',
          ),
        );
    try {
      _checkOwner();
      await client
          .from('profiles')
          .update({'avatar_path': path})
          .eq('id', owner)
          .select('id')
          .single();
    } catch (_) {
      if (client.auth.currentUser?.id == owner) {
        try {
          await client.storage.from('avatars').remove([path]);
        } catch (_) {
          /* Can be cleaned by owner later. */
        }
      }
      rethrow;
    }
    final old = previous?['avatar_path'] as String?;
    if (old != null &&
        old.startsWith('$owner/') &&
        client.auth.currentUser?.id == owner) {
      try {
        await client.storage.from('avatars').remove([old]);
      } catch (_) {
        /* Cleanup must not undo a saved profile. */
      }
    }
    return path;
  }
}

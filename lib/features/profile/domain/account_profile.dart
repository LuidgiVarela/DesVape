import 'dart:typed_data';

class AccountProfile {
  const AccountProfile({
    this.name = '',
    this.avatarPath,
    this.photo,
    this.pendingName = false,
  });
  final String name;
  final String? avatarPath;
  final Uint8List? photo;
  final bool pendingName;
}

String profileInitials(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return 'DV';
  String first(String word) =>
      String.fromCharCode(word.runes.first).toUpperCase();
  return first(words.first) + (words.length > 1 ? first(words.last) : '');
}

abstract interface class ProfileRemote {
  Future<AccountProfile> fetch();
  Future<void> saveName(String name);
  Future<String> uploadPhoto(Uint8List bytes);
}

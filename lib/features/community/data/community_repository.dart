import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/account_controller.dart';
import '../../gamification/data/gamification_repository.dart';
import '../../gamification/domain/gamification.dart';
import '../../profile/data/supabase_profile_remote.dart';

final communityRepositoryProvider = Provider.autoDispose<CommunityRepository?>((
  ref,
) {
  final id = ref.watch(
    accountProvider.select((a) => a.recovery || a.guest ? null : a.id),
  );
  final client = ref.watch(supabaseClientProvider);
  if (id == null || client == null) return null;
  return CommunityRepository(supabaseRpc(client, id));
});

final communityProfileSourceProvider = FutureProvider.autoDispose((ref) async {
  final owner = ref.watch(accountProvider.select((session) => session.id));
  final client = ref.watch(supabaseClientProvider);
  if (client == null || owner == null) return null;
  return SupabaseProfileRemote(client, owner).fetch();
});

typedef Membership = ({
  bool joined,
  bool rulesRequired,
  bool suspended,
  int count,
  String? roster,
  String? week,
});
typedef PublicProfile = ({
  String nickname,
  Uint8List? portrait,
  Map<String, String> equipment,
});

class Standing {
  Standing.fromJson(Json data)
    : handle = data['handle'] as String,
      name = data['nickname'] as String,
      mine = data['mine'] as bool,
      xp = data['xp'] as int,
      position = data['position'] as int;
  final String handle, name;
  final bool mine;
  final int xp, position;
}

class Leaderboard {
  Leaderboard.fromJson(Json data)
    : count = data['count'] as int,
      week = data['week'] as String,
      me = Standing.fromJson(data['me'] as Json),
      more = data['more'] as bool,
      rows = (data['rows'] as List)
          .cast<Json>()
          .map(Standing.fromJson)
          .toList();
  final int count;
  final String week;
  final Standing me;
  final bool more;
  final List<Standing> rows;
}

class CommunityRepository {
  CommunityRepository(this._rpc);
  static const rulesVersion = 1;
  final GamificationRpc _rpc;

  Future<Object?> _call(String method, [Json args = const {}]) =>
      _rpc('community_$method', args).timeout(const Duration(seconds: 12));

  Future<Membership> status() async {
    final result = await _call('status') as Json;
    return (
      joined: result['joined'] as bool,
      rulesRequired: result['rules_required'] == true,
      suspended: result['suspended'] as bool,
      week: result['week'] as String?,
      roster: result['roster'] as String?,
      count: result['count'] as int,
    );
  }

  Future<void> join({
    required bool shareName,
    required bool adult,
    required bool consent,
    required bool rulesAccepted,
    Uint8List? portrait,
  }) async {
    await _call('join', {
      'p_share_name': shareName,
      'p_adult': adult,
      'p_consent': consent,
      'p_rules_accepted': rulesAccepted,
      'p_rules_version': rulesVersion,
      'p_portrait': portrait == null ? null : base64Encode(portrait),
    });
  }

  Future<void> leave() async {
    await _call('leave');
  }

  Future<Leaderboard> ranking(bool weekly, {Standing? after}) async =>
      Leaderboard.fromJson(
        await _call('ranking', {
          'p_weekly': weekly,
          'p_limit': 20,
          'p_after_xp': after?.xp,
          'p_after_handle': after?.handle,
        }) as Json,
      );

  Future<PublicProfile> profile(String handle) async {
    final data = await _call('profile', {'p_handle': handle}) as Json;
    // Only accept the approved, fixed-size RGBA payload returned by the RPC.
    // A bad portrait should not hide the rest of the participant's profile.
    final image = data['portrait'];
    Uint8List? pixels;
    if (image is String && image.length == 49152) {
      try {
        final decoded = base64Decode(image);
        if (decoded.length == 96 * 96 * 4) pixels = decoded;
      } on FormatException {
        // The same placeholder covers absent, pending and unreadable photos.
      }
    }
    return (
      nickname: data['nickname'] as String,
      portrait: pixels,
      equipment: Map<String, String>.from(data['equipment'] as Map),
    );
  }

  Future<void> report(String handle, String reason) async {
    await _call('report', {'p_handle': handle, 'p_reason': reason});
  }

  Future<void> block(String handle) async {
    await _call('block', {'p_handle': handle});
  }
}

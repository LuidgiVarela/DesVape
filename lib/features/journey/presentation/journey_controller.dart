import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/open_database.dart';
import '../data/local_journey_repository.dart';
import '../domain/journey_repository.dart';
import '../domain/models.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  final db = openDatabase();
  ref.onDispose(() => unawaited(db.close()));
  return LocalJourneyRepository(db);
});
final journeyProvider =
    AsyncNotifierProvider<JourneyController, JourneySnapshot>(
      JourneyController.new,
    );

class JourneyController extends AsyncNotifier<JourneySnapshot> {
  bool _busy = false;
  @override
  Future<JourneySnapshot> build() =>
      ref.watch(journeyRepositoryProvider).load();

  /// Serialize UI mutations. Repository transactions provide storage atomicity.
  Future<bool> _write(
    Future<void> Function(JourneyRepository, DateTime) operation,
  ) async {
    if (_busy) return false;
    _busy = true;
    try {
      await operation(
        ref.read(journeyRepositoryProvider),
        ref.read(clockProvider)(),
      );
      state = AsyncData(await ref.read(journeyRepositoryProvider).load());
      return true;
    } finally {
      _busy = false;
    }
  }

  Future<bool> onboard(OnboardingInput input) =>
      _write((repo, now) => repo.completeOnboarding(input, now));
  Future<bool> recordPuff() => _write((repo, now) => repo.recordPuff(now));
  Future<bool> undoPuff() => _write((repo, now) => repo.undoLastPuff(now));
  Future<bool> confirmToday() => _write((repo, now) => repo.confirmToday(now));
  Future<bool> completeCraving(String id) =>
      _write((repo, now) => repo.completeCraving(now, id));
}

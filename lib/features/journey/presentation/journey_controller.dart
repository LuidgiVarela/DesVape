import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:drift/native.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/open_database.dart';
import '../../../core/database/app_database.dart';
import '../data/demo_journey_repository.dart';
import '../../../core/observability/product_events.dart';
import '../data/local_journey_repository.dart';
import '../domain/journey_repository.dart';
import '../domain/models.dart';
import '../../account/presentation/account_controller.dart';

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
final screenshotDemoProvider = Provider<bool>(
  (ref) =>
      kDebugMode &&
      const bool.fromEnvironment('SCREENSHOT_DEMO') &&
      ref.watch(
        accountProvider.select((account) => account.guest && !account.signedIn),
      ),
);
final localDatabaseProvider = Provider((ref) {
  final scope = ref.watch(accountProvider.select((s) => s.localScope));
  final db = ref.watch(screenshotDemoProvider)
      ? AppDatabase(NativeDatabase.memory())
      : openDatabase(scope: scope);
  ref.onDispose(() => unawaited(db.close()));
  return db;
});
final journeyRepositoryProvider = Provider<JourneyRepository>((ref) {
  final db = ref.watch(localDatabaseProvider);
  return ref.watch(screenshotDemoProvider)
      ? DemoJourneyRepository(db)
      : LocalJourneyRepository(db);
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

  Future<void> refreshFromDisk() async {
    final repository = ref.read(journeyRepositoryProvider);
    final data = await repository.load();
    if (ref.mounted &&
        identical(repository, ref.read(journeyRepositoryProvider))) {
      state = AsyncData(data);
    }
  }

  /// Serialize UI mutations. Repository transactions provide storage atomicity.
  Future<bool> _write(
    Future<void> Function(JourneyRepository, DateTime) operation,
  ) async {
    if (_busy) return false;
    _busy = true;
    final repository = ref.read(journeyRepositoryProvider);
    try {
      await operation(repository, ref.read(clockProvider)());
      final snapshot = await repository.load();
      if (!ref.mounted ||
          !identical(repository, ref.read(journeyRepositoryProvider))) {
        return false;
      }
      state = AsyncData(snapshot);
      return true;
    } finally {
      _busy = false;
    }
  }

  Future<bool> onboard(OnboardingInput input) async {
    final saved = await _write(
      (repo, now) => repo.completeOnboarding(input, now),
    );
    if (saved) productTelemetry.event(ProductEvent.onboardingCompleted);
    return saved;
  }

  Future<bool> savePersonalDetails(String name, int avatarIndex) =>
      _write((repo, _) => repo.savePersonalDetails(name, avatarIndex));
  Future<bool> saveAppearance(AppAppearance appearance) =>
      _write((repo, _) => repo.saveAppearance(appearance));
  Future<bool> recordPuff() => _write((repo, now) => repo.recordPuff(now));
  Future<bool> undoPuff() => _write((repo, now) => repo.undoLastPuff(now));
  Future<bool> confirmToday() => _write((repo, now) => repo.confirmToday(now));
  Future<bool> completeCraving(String id) async {
    final saved = await _write((repo, now) => repo.completeCraving(now, id));
    if (saved) productTelemetry.event(ProductEvent.cravingCompleted);
    return saved;
  }
}

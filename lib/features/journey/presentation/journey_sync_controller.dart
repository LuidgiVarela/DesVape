import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../account/presentation/account_controller.dart';
import '../../distractions/presentation/activity_providers.dart';
import '../../profile/presentation/support_preferences_provider.dart';
import '../data/journey_sync.dart';
import 'journey_controller.dart';

enum JourneySyncStatus { unavailable, local, syncing, synced, pending, failed }

final journeyExchangeProvider = Provider<JourneyExchange?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : supabaseJourney(client);
});

final journeySyncProvider =
    NotifierProvider<JourneySyncController, JourneySyncStatus>(
      JourneySyncController.new,
    );

class JourneySyncController extends Notifier<JourneySyncStatus> {
  JourneySync? _service;
  Timer? _retry, _debounce;
  bool _active = true;
  bool _enabled = false;
  bool _reload = false;

  @override
  JourneySyncStatus build() {
    final owner = ref.watch(
      accountProvider.select((a) => a.recovery ? null : a.id),
    );
    final exchange = ref.watch(journeyExchangeProvider);
    _service = null;
    _enabled = _reload = false;
    if (owner == null || exchange == null) return JourneySyncStatus.unavailable;
    final db = ref.watch(localDatabaseProvider);
    final service = JourneySync(db, owner, exchange);
    _service = service;
    final stream = db
        .tableUpdates(const TableUpdateQuery.onTableName('journey_changes'))
        .listen((_) {
          if (!_current(service) || !_active || !_enabled) return;
          _debounce?.cancel();
          _debounce = Timer(const Duration(seconds: 1), sync);
        });
    ref.onDispose(() {
      service.close();
      _retry?.cancel();
      _debounce?.cancel();
      unawaited(stream.cancel());
    });
    unawaited(_initialize(service));
    return JourneySyncStatus.unavailable;
  }

  bool _current(JourneySync service) =>
      ref.mounted && identical(service, _service);

  Future<void> _initialize(JourneySync service) async {
    try {
      final enabled = await service.enabled();
      if (!_current(service)) return;
      _enabled = enabled;
      state = enabled ? JourneySyncStatus.pending : JourneySyncStatus.local;
      if (enabled && _active) await sync();
    } catch (_) {
      if (_current(service)) state = JourneySyncStatus.failed;
    }
  }

  void foreground(bool value) {
    _active = value;
    if (value && _enabled) {
      unawaited(sync());
    } else {
      _retry?.cancel();
      _debounce?.cancel();
    }
  }

  Future<void> sync({bool? enable}) async {
    final service = _service;
    if (service == null ||
        state == JourneySyncStatus.syncing ||
        (enable == null && !_enabled)) {
      return;
    }
    state = JourneySyncStatus.syncing;
    _retry?.cancel();
    _debounce?.cancel();
    try {
      if (enable != null) {
        await service.setEnabled(enable);
        if (!_current(service)) return;
        _enabled = enable;
      }
      if (!_enabled) {
        state = JourneySyncStatus.local;
        return;
      }
      final changed = await service.run();
      if (!_current(service)) return;
      if (changed || _reload) {
        _reload = true;
        await ref.read(journeyProvider.notifier).refreshFromDisk();
        if (!_current(service)) return;
        ref.invalidate(activityProgressProvider);
        ref.invalidate(supportPreferencesProvider);
        _reload = false;
      }
      state = JourneySyncStatus.synced;
    } catch (_) {
      if (_current(service)) {
        state = _enabled ? JourneySyncStatus.pending : JourneySyncStatus.failed;
      }
    } finally {
      if (_current(service) && _active && _enabled) {
        _retry = Timer(const Duration(minutes: 1), sync);
      }
    }
  }
}

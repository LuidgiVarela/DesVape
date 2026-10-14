import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../journey/presentation/journey_controller.dart';
import '../data/support_preferences_repository.dart';

final supportPreferencesRepositoryProvider = Provider(
  (ref) => SupportPreferencesRepository(ref.watch(localDatabaseProvider)),
);
final supportPreferencesProvider = FutureProvider(
  (ref) => ref.watch(supportPreferencesRepositoryProvider).load(),
);

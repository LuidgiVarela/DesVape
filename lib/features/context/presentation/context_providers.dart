import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../journey/presentation/journey_controller.dart';
import '../data/context_repository.dart';

final contextRepositoryProvider = Provider(
  (ref) => ContextRepository(ref.watch(localDatabaseProvider)),
);
final contextDataProvider = FutureProvider((ref) {
  ref.watch(journeyProvider); // Includes undo and account changes.
  return ref.watch(contextRepositoryProvider).load();
});

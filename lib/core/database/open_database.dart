import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

AppDatabase openDatabase({String scope = 'guest'}) => AppDatabase(
  LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    if (scope == 'locked') return NativeDatabase.memory();
    if (!RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(scope)) {
      throw ArgumentError('Invalid account scope');
    }
    final filename = scope == 'guest'
        ? 'desvape.sqlite'
        : 'desvape-account-$scope.sqlite';
    return NativeDatabase.createInBackground(
      File('${directory.path}/$filename'),
    );
  }),
);

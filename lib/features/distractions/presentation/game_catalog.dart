import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../craving/presentation/block_fit_round.dart';
import '../domain/activity_session.dart';
import '../domain/details_game.dart';
import '../domain/paths_game.dart';

int gameLevelCount(ActivityGame game) => switch (game) {
  ActivityGame.paths => PathLevels.all.length,
  ActivityGame.shapes => FitLevels.all.length,
  ActivityGame.garden => 12,
  ActivityGame.details => DetailScenes.all.length,
};
String gameTitle(AppLocalizations s, ActivityGame game) => switch (game) {
  ActivityGame.paths => s.pathsTitle,
  ActivityGame.shapes => s.shapesTitle,
  ActivityGame.garden => s.gardenTitle,
  ActivityGame.details => s.detailsTitle,
};
String gameDescription(AppLocalizations s, ActivityGame game) => switch (game) {
  ActivityGame.paths => s.pathsDescription,
  ActivityGame.shapes => s.shapesDescription,
  ActivityGame.garden => s.gardenDescription,
  ActivityGame.details => s.detailsDescription,
};
IconData gameIcon(ActivityGame game) => switch (game) {
  ActivityGame.paths => Icons.route_outlined,
  ActivityGame.shapes => Icons.extension_outlined,
  ActivityGame.garden => Icons.local_florist_outlined,
  ActivityGame.details => Icons.search_rounded,
};
String gameRoute(ActivityGame game) =>
    '/vontade/${switch (game) {
      ActivityGame.paths => 'caminhos',
      ActivityGame.shapes => 'encaixar',
      ActivityGame.garden => 'distrair',
      ActivityGame.details => 'detalhes',
    }}';
String targetLabel(AppLocalizations s, String id) => switch (id) {
  'key' => s.objectKey,
  'blueCup' => s.objectBlueCup,
  'scissors' => s.objectScissors,
  'wateringCan' => s.objectWateringCan,
  'butterfly' => s.objectButterfly,
  'apple' => s.objectApple,
  'bird' => s.objectBird,
  'book' => s.objectBook,
  'ochreBook' => s.objectOchreBook,
  'whiteCup' => s.objectWhiteCup,
  _ => s.objectShell,
};

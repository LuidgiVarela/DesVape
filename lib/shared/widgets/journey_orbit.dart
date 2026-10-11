import 'package:flutter/material.dart';

import '../../core/design/app_tokens.dart';

/// Code-native decorative motif; intentionally no mascot or bitmap dependency.
class JourneyOrbit extends StatelessWidget {
  const JourneyOrbit({
    this.size = 176,
    this.progress = .72,
    this.icon = Icons.north_east_rounded,
    super.key,
  });
  final double size;
  final double progress;
  final IconData icon;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(13),
            child: SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 2,
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.surface,
                strokeCap: StrokeCap.round,
              ),
            ),
          ),
          Container(
            width: size * .62,
            height: size * .62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.hero,
            ),
            child: Icon(icon, size: size * .27, color: AppColors.lime),
          ),
        ],
      ),
    ),
  );
}

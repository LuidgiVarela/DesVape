import 'package:flutter/material.dart';

class PauseDial extends StatelessWidget {
  const PauseDial({
    required this.remaining,
    required this.progress,
    required this.label,
    this.inhale = true,
    this.breathing = false,
    super.key,
  });
  final int remaining;
  final double progress;
  final String label;
  final bool inhale;
  final bool breathing;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: ExcludeSemantics(
      child: Center(
        child: SizedBox.square(
          dimension: 216,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.square(
                dimension: 208,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 350),
                  builder: (context, value, _) => CircularProgressIndicator(
                    value: value,
                    color: Theme.of(context).colorScheme.primary,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .outlineVariant,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
              AnimatedScale(
                scale: !breathing || inhale ? 1 : .9,
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                child: Container(
                  width: 174,
                  height: 174,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primaryContainer,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(36),
                child: FittedBox(
                  child: Text(
                    '${remaining ~/ 60}:${(remaining % 60).toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

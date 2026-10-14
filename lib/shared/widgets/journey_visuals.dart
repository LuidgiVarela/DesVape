import 'package:flutter/material.dart';

import '../../core/design/app_tokens.dart';

/// Presentation-only building blocks shared by journey screens.
class PageHeading extends StatelessWidget {
  const PageHeading({required this.title, this.eyebrow, super.key});
  final String title;
  final String? eyebrow;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 24, top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ],
    ),
  );
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    required this.label,
    required this.value,
    required this.child,
    this.icon = Icons.auto_awesome_outlined,
    this.detail,
    this.compact = false,
    this.visual,
    this.headerAdornment,
    super.key,
  });
  final String label;
  final String value;
  final Widget child;
  final IconData icon;
  final String? detail;
  final bool compact;
  final Widget? visual;
  final Widget? headerAdornment;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 20),
    padding: EdgeInsets.all(compact ? 20 : 24),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(32),
      color: AppColors.hero,
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: AppColors.onHeroMuted, height: 1.45),
      child: Column(
        crossAxisAlignment: visual == null
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          ?visual,
          if (visual != null)
            Text(label)
          else
            Row(
              children: [
                Icon(icon, color: AppColors.lime, size: 22),
                const SizedBox(width: 10),
                Expanded(child: Text(label)),
                ?headerAdornment,
              ],
            ),
          SizedBox(height: compact ? 12 : 18),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            child: Text(
              value,
              key: ValueKey(value),
              textAlign: visual == null ? TextAlign.start : TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.onHero,
                fontSize: compact ? 28 : 38,
              ),
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 4),
            Text(
              detail!,
              style: const TextStyle(
                color: AppColors.onHeroMuted,
                fontSize: 18,
              ),
            ),
          ],
          SizedBox(height: compact ? 12 : 18),
          child,
        ],
      ),
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    required this.icon,
    required this.label,
    this.value,
    super.key,
  });
  final IconData icon;
  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              if (value != null) ...[
                const SizedBox(height: 3),
                Text(value!, style: Theme.of(context).textTheme.titleMedium),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

class ProgressTrack extends StatelessWidget {
  const ProgressTrack({
    required this.value,
    required this.label,
    this.dark = false,
    super.key,
  });
  final double value;
  final String label;
  final bool dark;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: value),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 400),
    builder: (context, value, _) => LinearProgressIndicator(
      value: value,
      semanticsLabel: label,
      minHeight: 6,
      color: dark ? AppColors.lime : Theme.of(context).colorScheme.primary,
      backgroundColor: dark
          ? const Color(0xFF3C6257)
          : Theme.of(context).colorScheme.outlineVariant,
    ),
  );
}

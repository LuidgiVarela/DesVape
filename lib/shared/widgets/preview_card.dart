import 'package:flutter/material.dart';

import '../../core/design/app_tokens.dart';
import '../../core/l10n/generated/app_localizations.dart';

class PreviewCard extends StatelessWidget {
  const PreviewCard({
    required this.icon,
    required this.title,
    required this.description,
    this.highlighted = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: highlighted
            ? Theme.of(context).colorScheme.primaryContainer
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        boxShadow: AppShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 28),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppLocalizations.of(context).previewLabel,
            style: theme.textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}

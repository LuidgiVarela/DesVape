import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/generated/app_localizations.dart';

class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _navigationInsets = EdgeInsets.fromLTRB(16, 4, 16, 8);

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final labels = [
      strings.todayTab,
      strings.progressTab,
      strings.communityTab,
      strings.profileTab,
    ];
    final theme = Theme.of(context);
    final style =
        theme.navigationBarTheme.labelTextStyle?.resolve({
          WidgetState.selected,
        }) ??
        theme.textTheme.labelMedium;
    final media = MediaQuery.of(context);
    final available =
        (media.size.width - _navigationInsets.horizontal) / labels.length;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: media.textScaler,
    );
    final hideLabels = labels.any((label) {
      painter.text = TextSpan(text: label, style: style);
      painter.layout();
      return painter.width > available;
    });
    painter.dispose();
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: _navigationInsets,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: NavigationBar(
            labelBehavior: hideLabels
                ? NavigationDestinationLabelBehavior.alwaysHide
                : null,
            indicatorColor: hideLabels
                ? theme.colorScheme.secondaryContainer
                : null,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.wb_sunny_outlined),
                selectedIcon: const Icon(Icons.wb_sunny_rounded),
                label: strings.todayTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bar_chart_outlined),
                selectedIcon: const Icon(Icons.bar_chart_rounded),
                label: strings.progressTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outline_rounded),
                selectedIcon: const Icon(Icons.people_rounded),
                label: strings.communityTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const Icon(Icons.person_rounded),
                label: strings.profileTab,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

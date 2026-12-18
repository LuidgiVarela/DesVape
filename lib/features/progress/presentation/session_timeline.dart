import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../shared/widgets/metric_card.dart';
import '../../journey/domain/models.dart';
import '../../journey/presentation/journey_format.dart';

class SessionTimeline extends StatefulWidget {
  const SessionTimeline({required this.sessions, required this.now, super.key});
  final List<QuitSession> sessions;
  final DateTime now;
  @override
  State<SessionTimeline> createState() => _SessionTimelineState();
}

class _SessionTimelineState extends State<SessionTimeline> {
  int _visible = 2;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final previous = widget.sessions
        .where((session) => session.endedAt != null)
        .lastOrNull;
    return MetricCard(
      title: s.sessionHistory,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final session in widget.sessions.reversed.take(_visible))
            Tooltip(
              message: session.endedAt == null
                  ? s.startDateLabel(dateText(session.startedAt, s.localeName))
                  : s.sessionPeriod(
                      dateText(session.startedAt, s.localeName),
                      dateText(session.endedAt!, s.localeName),
                    ),
              triggerMode: TooltipTriggerMode.tap,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Icon(
                        session.endedAt == null
                            ? Icons.radio_button_checked
                            : Icons.circle_outlined,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.endedAt == null
                                ? s.activeSession
                                : session == previous
                                ? s.previousSession
                                : s.olderSession,
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            compactDurationText(
                              s,
                              session.durationAt(widget.now),
                            ),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (durationDetail(session.durationAt(widget.now)) !=
                              null)
                            Text(
                              durationDetail(session.durationAt(widget.now))!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          const SizedBox(height: 4),
                          Text(
                            '${dateText(session.startedAt, s.localeName).split(' ').first} — ${session.endedAt == null ? s.todayTab : dateText(session.endedAt!, s.localeName).split(' ').first}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_visible < widget.sessions.length)
            TextButton(
              onPressed: () => setState(() => _visible += 2),
              child: Text(s.showOlderSessions),
            ),
          if (_visible > 2)
            TextButton(
              onPressed: () => setState(() => _visible = 2),
              child: Text(s.showFewerSessions),
            ),
        ],
      ),
    );
  }
}

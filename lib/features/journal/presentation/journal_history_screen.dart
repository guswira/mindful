import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../shared/widgets/glass_page_scaffold.dart';
import 'journal_history_view.dart';

/// Full-page journal history (`/journal/history`) — [JournalHistoryView]
/// under a "Journal history" bar. A two-column Mindfulness tab shows the
/// same view beside today's journal instead. See SPEC.md Mindfulness Tab.
class JournalHistoryScreen extends StatelessWidget {
  const JournalHistoryScreen({this.now, super.key});

  /// Overrides the current time (tests).
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return GlassPageScaffold(
      title: Text(context.l10n.journalHistoryTitle),
      body: JournalHistoryView(now: now),
    );
  }
}

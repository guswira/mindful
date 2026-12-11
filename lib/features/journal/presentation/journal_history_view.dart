import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../data/journal_entries_controller.dart';
import '../domain/journal_entry.dart';
import '../domain/journal_grouping.dart';
import 'journal_calendar_card.dart';
import 'journal_tab_list.dart';

/// How long typing has to pause before the history is searched again —
/// each search scans and regroups every entry.
const journalSearchDebounce = Duration(milliseconds: 250);

/// The journal history as a scroll view: search, a month calendar, and the
/// entries grouped by day. Tapping a day narrows the list to it; a search
/// query looks across every month instead. The body of
/// [JournalHistoryScreen], and the right column of a two-column
/// Mindfulness tab. See SPEC.md Mindfulness Tab.
class JournalHistoryView extends ConsumerStatefulWidget {
  const JournalHistoryView({
    this.now,
    this.padding = const EdgeInsets.fromLTRB(20, Spacing.sm, 20, 40),
    super.key,
  });

  /// Overrides the current time (tests).
  final DateTime? now;

  /// Around the whole list.
  final EdgeInsets padding;

  @override
  ConsumerState<JournalHistoryView> createState() => _JournalHistoryViewState();
}

class _JournalHistoryViewState extends ConsumerState<JournalHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  late final DateTime _today = DateUtils.dateOnly(widget.now ?? DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);
  DateTime? _selected;
  String _query = '';
  Timer? _searchDebounce;
  List<JournalEntry>? _countedEntries;
  Map<DateTime, int> _countsByDay = const {};

  bool get _searching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(journalSearchDebounce, () {
      if (mounted) setState(() => _query = value);
    });
  }

  /// The calendar's per-day counts, recounted only when the entries change
  /// (not on every month/day tap).
  Map<DateTime, int> _countsFor(List<JournalEntry> entries) {
    if (!identical(entries, _countedEntries)) {
      _countedEntries = entries;
      _countsByDay = journalEntryCountsByDay(entries);
    }
    return _countsByDay;
  }

  void _changeMonth(int delta) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
    _selected = null;
  });

  void _toggleDay(DateTime day) =>
      setState(() => _selected = day == _selected ? null : day);

  List<JournalEntry> _visible(List<JournalEntry> entries) {
    final selected = _selected;
    if (_searching) {
      return searchJournalEntries(entries, _query);
    }
    if (selected != null) {
      return journalEntriesOnDay(entries, selected);
    }
    return journalEntriesInMonth(entries, _month);
  }

  String _emptyLabel(AppLocalizations l10n) {
    final selected = _selected;
    if (_searching) {
      return l10n.journalEmpty;
    }
    if (selected != null) {
      return l10n.journalHistoryDayEmpty(DateFormat.MMMd().format(selected));
    }
    return l10n.journalHistoryMonthEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = ref.watch(journalEntriesProvider).valueOrNull ?? const [];
    final padding = widget.padding;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding.copyWith(bottom: 0),
          sliver: SliverToBoxAdapter(
            child: JournalSearchField(
              controller: _searchController,
              onChanged: _onQueryChanged,
            ),
          ),
        ),
        if (!_searching)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              padding.left,
              Spacing.sm,
              padding.right,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: JournalCalendarCard(
                month: _month,
                today: _today,
                countsByDay: _countsFor(entries),
                selected: _selected,
                onMonthChanged: _changeMonth,
                onDayTap: _toggleDay,
              ),
            ),
          ),
        SliverPadding(
          padding: padding.copyWith(top: 0),
          sliver: JournalGroupedSliverList(
            items: groupJournalEntriesByDay(
              _visible(entries),
              // Search spans years; a month's days don't need one.
              (_searching ? DateFormat.yMMMEd() : DateFormat.MMMEd()).format,
            ),
            emptyLabel: _emptyLabel(l10n),
          ),
        ),
      ],
    );
  }
}

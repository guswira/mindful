import 'package:flutter/material.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../domain/money_list_items.dart';
import '../../domain/money_partner.dart';
import 'entry_card.dart';
import 'money_list_formats.dart';

/// [items] (day headers + entries, see buildMoneyListItems) as a lazy
/// sliver — only the rows on screen are built, since every entry is a
/// glass card. Entries whose owner is [partner] are drawn as theirs.
class SliverGroupedEntries extends StatelessWidget {
  const SliverGroupedEntries({required this.items, this.partner, super.key});

  final List<MoneyListItem> items;

  /// The linked partner, if any.
  final MoneyPartner? partner;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SliverToBoxAdapter(child: _NoEntries());
    }
    return SliverList.builder(itemCount: items.length, itemBuilder: _row);
  }

  Widget _row(BuildContext context, int index) => switch (items[index]) {
    final MoneyDayHeaderItem header => Padding(
      // Inset by the cards' padding, so the day's total lines up with
      // the entry amounts under it.
      padding: const EdgeInsets.fromLTRB(Spacing.md, 0, Spacing.md, Spacing.xs),
      child: _DateGroupHeader(header: header),
    ),
    MoneyEntryItem(:final entry, :final lastOfDay) => Padding(
      padding: EdgeInsets.only(
        bottom: lastOfDay ? Spacing.sm + Spacing.xs : Spacing.sm,
      ),
      child: EntryCard(
        entry: entry,
        owner: entry.userId == partner?.id ? partner : null,
        partnerLinked: partner != null,
      ),
    ),
  };
}

/// "Nothing in this period" under the pills.
class _NoEntries extends StatelessWidget {
  const _NoEntries();

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
      child: Center(
        child: Text(
          context.l10n.moneyNoEntriesInPeriod,
          style: TextStyle(color: glass.textMuted),
        ),
      ),
    );
  }
}

/// The day's label, with what was spent (and earned, if anything) that
/// day on the right — every entry, bills included.
class _DateGroupHeader extends StatelessWidget {
  const _DateGroupHeader({required this.header});

  final MoneyDayHeaderItem header;

  /// "Today" / "Yesterday" / "Mon, Oct 26" — read at build time, so the
  /// labels follow midnight.
  static String _label(AppLocalizations l10n, DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) {
      return l10n.commonToday;
    }
    if (day == today.subtract(const Duration(days: 1))) {
      return l10n.commonYesterday;
    }
    return MoneyListFormats.current.dayHeader.format(day);
  }

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final format = MoneyListFormats.current.amount;
    final MoneyDayHeaderItem(:spent, :earned) = header;
    return Row(
      children: [
        Expanded(
          child: Text(
            _label(context.l10n, header.day),
            style: TextStyle(color: glass.textHint, fontSize: 12),
          ),
        ),
        if (earned > 0)
          Text(
            '+${format.format(earned)}',
            style: TextStyle(color: glass.moneyAccent, fontSize: 12),
          ),
        if (earned > 0 && spent > 0) const SizedBox(width: Spacing.sm),
        if (spent > 0)
          Text(
            '-${format.format(spent)}',
            style: TextStyle(color: glass.moneySpending, fontSize: 12),
          ),
      ],
    );
  }
}

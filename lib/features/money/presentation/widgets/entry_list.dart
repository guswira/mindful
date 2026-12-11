import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/spacing.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../../shared/widgets/intro_card.dart';
import '../../domain/money_partner.dart';
import '../add_money_sheet.dart';
import '../money_list_providers.dart';
import '../money_partner_providers.dart';
import '../money_period.dart';
import 'money_entry_rows.dart';

/// Money entries filtered by a glass pill period selector and grouped by
/// date, newest first — a sliver for the Money tab's CustomScrollView, so
/// only the entry cards on screen are built. See SPEC.md Money Flow
/// Feature Money Flow Tab, Entry List.
class EntryList extends ConsumerWidget {
  const EntryList({super.key});

  static String _labelFor(AppLocalizations l10n, MoneyPeriod period) =>
      switch (period) {
        MoneyPeriod.today => l10n.commonToday,
        MoneyPeriod.week => l10n.moneyPeriodThisWeek,
        MoneyPeriod.month => l10n.moneyPeriodThisMonth,
        MoneyPeriod.all => l10n.moneyPeriodAll,
      };

  static String _scopeLabel(
    AppLocalizations l10n,
    MoneyScope scope,
    MoneyPartner partner,
  ) => switch (scope) {
    MoneyScope.together => l10n.moneyScopeTogether,
    MoneyScope.mine => l10n.moneyScopeMine,
    MoneyScope.partner => partner.firstName,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(moneyPeriodProvider);
    final partner = ref.watch(moneyPartnerProvider).valueOrNull;
    final scope = partner == null
        ? MoneyScope.mine
        : ref.watch(moneyScopeProvider);
    final presence = ref.watch(moneyEntriesPresenceProvider);
    // Nothing recorded at all (and no partner's to show) — the intro
    // replaces the pills and an empty list, which would have nothing to
    // filter.
    if (partner == null && presence?.any == false) {
      return const SliverToBoxAdapter(child: _SpendingIntro());
    }
    final query = (range: period.rangeEndingAt(DateTime.now()), scope: scope);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _controls(
            context,
            ref,
            period: period,
            scope: scope,
            partner: partner,
            noSpending: presence != null && !presence.anySpending,
          ),
        ),
        MoneyEntryRows(query: query, partner: partner),
      ],
    );
  }

  /// The spending intro (until the first spending), the scope pills
  /// (while linked) and the period pills, above the list.
  Widget _controls(
    BuildContext context,
    WidgetRef ref, {
    required MoneyPeriod period,
    required MoneyScope scope,
    required MoneyPartner? partner,
    required bool noSpending,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (noSpending) ...[
        const _SpendingIntro(),
        const SizedBox(height: Spacing.md),
      ],
      if (partner != null) ...[
        _PillRow<MoneyScope>(
          values: MoneyScope.values,
          selected: scope,
          labelFor: (scope) => _scopeLabel(context.l10n, scope, partner),
          onChanged: ref.read(moneyScopeProvider.notifier).select,
        ),
        const SizedBox(height: Spacing.sm),
      ],
      _PillRow<MoneyPeriod>(
        values: MoneyPeriod.values,
        selected: period,
        labelFor: (period) => _labelFor(context.l10n, period),
        onChanged: ref.read(moneyPeriodProvider.notifier).select,
      ),
      const SizedBox(height: Spacing.sm),
    ],
  );
}

/// Shown until the first spending entry is recorded.
class _SpendingIntro extends StatelessWidget {
  const _SpendingIntro();

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final l10n = context.l10n;
    return IntroCard(
      icon: Icons.account_balance_wallet_outlined,
      color: glass.moneyAccent,
      title: l10n.moneySpendingIntroTitle,
      body: l10n.moneySpendingIntroBody,
      actionLabel: l10n.moneySpendingIntroAction,
      onAction: () => showGlassBottomSheet(
        context: context,
        builder: (_) => const AddMoneySheet(),
      ),
    );
  }
}

/// A Wrap of glass pills, one per value; the selected one moneyAccent.
class _PillRow<T> extends StatelessWidget {
  const _PillRow({
    required this.values,
    required this.selected,
    required this.labelFor,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        for (final period in values)
          GestureDetector(
            onTap: () => onChanged(period),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: period == selected
                    ? glass.moneyAccent.withValues(alpha: 0.18)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: period == selected
                      ? glass.moneyAccent.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.12),
                  width: 0.5,
                ),
              ),
              child: Text(
                labelFor(period),
                style: TextStyle(
                  color: period == selected
                      ? glass.moneyAccent
                      : glass.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

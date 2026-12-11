import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/platform/platform_features.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/widgets/blob_background.dart';
import '../../../shared/widgets/glass_icon_button.dart';
import '../../../shared/widgets/split_tab_layout.dart';
import 'money_partner_providers.dart';
import 'partner/money_partner_flow.dart';
import 'widgets/budget_card.dart';
import 'widgets/entry_list.dart';
import 'widgets/partner_spending_card.dart';
import 'widgets/recap_section.dart';

/// Budget gauge, filtered entry list and a spending recap — adding goes
/// through the nav bar's write button. While linked, a card with the
/// partner's spending too. See SPEC.md Money Flow Feature Money Flow Tab.
///
/// Opening the tab (and pulling down, or the refresh button with a mouse)
/// reloads the partner's spending, which app-open sync only refreshes
/// every 5 minutes.
///
/// Two columns where there's room ([SplitTabLayout]): every budget, the
/// partner card and the recap (open) on the left, the entries on the
/// right.
class MoneyTab extends ConsumerStatefulWidget {
  const MoneyTab({super.key});

  @override
  ConsumerState<MoneyTab> createState() => _MoneyTabState();
}

class _MoneyTabState extends ConsumerState<MoneyTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshPartner());
  }

  Future<void> _refreshPartner() async {
    if (!mounted) return;
    try {
      await refreshMoneyPartner(ProviderScope.containerOf(context));
    } catch (error) {
      // Offline — the cached partner spending stays on screen.
      debugPrint('Partner spending refresh failed: $error');
    }
  }

  /// 88 at the bottom clears the nav bar.
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(20, 20, 20, 88);

  /// Pull-to-refresh needs a finger; with a mouse (Mac, a browser) the
  /// header gets a button instead.
  VoidCallback? get _refreshButton => isPhonePlatform ? null : _refreshPartner;

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    return Scaffold(
      backgroundColor: glass.background,
      body: RepaintBoundary(
        child: BlobBackground(
          maxContentWidth: AppLayout.listDetailMaxWidth(context),
          child: SafeArea(
            bottom: false,
            child: SplitTabLayout(
              padding: _padding,
              gap: Spacing.lg,
              primaryFlex: 5,
              secondaryFlex: 6,
              header: (padding) => Padding(
                padding: padding.copyWith(bottom: Spacing.md),
                child: _MoneyTabHeader(onRefresh: _refreshButton),
              ),
              single: _buildSingle,
              primary: _buildOverview,
              secondary: _buildEntries,
            ),
          ),
        ),
      ),
    );
  }

  /// The phone column: header, budget, partner, recap, then the entries.
  Widget _buildSingle(EdgeInsets padding) => RefreshIndicator(
    onRefresh: _refreshPartner,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: padding.copyWith(bottom: 0),
          sliver: SliverMainAxisGroup(
            slivers: [
              SliverList(
                delegate: SliverChildListDelegate([
                  _MoneyTabHeader(onRefresh: _refreshButton),
                  const SizedBox(height: 16),
                  const BudgetCard(),
                  const SizedBox(height: 16),
                  const PartnerSpendingCard(),
                  const RecapSection(),
                  const SizedBox(height: 16),
                ]),
              ),
              // Lazy: only the entry cards on screen are built.
              const EntryList(),
            ],
          ),
        ),
        SliverToBoxAdapter(child: SizedBox(height: padding.bottom)),
      ],
    ),
  );

  /// Two-column left: every budget, the partner card and this month's
  /// recap, open.
  Widget _buildOverview(EdgeInsets padding) => ListView(
    padding: padding,
    children: const [
      BudgetCard(showAll: true),
      SizedBox(height: 16),
      PartnerSpendingCard(),
      RecapSection(initiallyExpanded: true),
    ],
  );

  /// Two-column right: the scope/period pills and the entries, lazily.
  Widget _buildEntries(EdgeInsets padding) => RefreshIndicator(
    onRefresh: _refreshPartner,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [SliverPadding(padding: padding, sliver: const EntryList())],
    ),
  );
}

/// Title + the linked-partner button (link when not linked).
class _MoneyTabHeader extends ConsumerWidget {
  const _MoneyTabHeader({this.onRefresh});

  /// Shows a refresh button (no pull-to-refresh with a mouse).
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final partner = ref.watch(moneyPartnerProvider).valueOrNull;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.moneyTabTitle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        if (onRefresh case final refresh?) ...[
          GlassIconButton(
            icon: Icons.refresh_rounded,
            tooltip: l10n.commonRefresh,
            onTap: refresh,
          ),
          const SizedBox(width: Spacing.sm),
        ],
        GlassIconButton(
          icon: partner == null
              ? Icons.group_add_outlined
              : Icons.people_alt_outlined,
          iconColor: partner == null ? Colors.white60 : glass.moneyAccent,
          tooltip: partner == null
              ? l10n.moneyLinkTitle
              : l10n.moneyPartnerButton,
          onTap: () => openMoneyPartner(context, partner),
        ),
      ],
    );
  }
}

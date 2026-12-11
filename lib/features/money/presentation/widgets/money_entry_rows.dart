import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/money_list_items.dart';
import '../../domain/money_partner.dart';
import '../money_list_providers.dart';
import 'grouped_entries.dart';

/// The entry list's rows for [query].
///
/// While a new query's entries load — the tab's first open, a period or
/// scope pill tap — the rows already on screen stay up instead of a
/// spinner. The entries come from the local cache in a frame or two, so a
/// spinner there only ever flickered.
class MoneyEntryRows extends ConsumerStatefulWidget {
  const MoneyEntryRows({required this.query, required this.partner, super.key});

  final MoneyListQuery query;

  /// The linked partner, for badging their entries; null when not linked.
  final MoneyPartner? partner;

  @override
  ConsumerState<MoneyEntryRows> createState() => _MoneyEntryRowsState();
}

class _MoneyEntryRowsState extends ConsumerState<MoneyEntryRows> {
  List<MoneyListItem>? _shown;

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(moneyListItemsProvider(widget.query));
    if (items case AsyncData(:final value)) {
      _shown = value;
    }
    final shown = _shown;
    if (items is AsyncError || shown == null) {
      return const SliverToBoxAdapter();
    }
    return SliverGroupedEntries(items: shown, partner: widget.partner);
  }
}

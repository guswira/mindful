import 'package:flutter/material.dart' show DateTimeRange;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entry_type.dart';
import '../domain/money_entry.dart';
import '../domain/money_list_items.dart';
import 'money_partner_providers.dart';
import 'money_providers.dart';

// Hand-written providers — see SPEC.md Stack decisions, Code generation.

/// What the Money tab's entry list shows: the period's range (null = all)
/// and whose entries.
typedef MoneyListQuery = ({DateTimeRange? range, MoneyScope scope});

/// The entry list's rows (day headers + entries) for a [MoneyListQuery].
/// Merged, sorted and grouped here rather than in build(), so it only
/// recomputes when the entries, range or scope change.
final moneyListItemsProvider = Provider.autoDispose
    .family<AsyncValue<List<MoneyListItem>>, MoneyListQuery>((ref, query) {
      const none = AsyncData<List<MoneyEntry>>([]);
      final mine = query.scope == MoneyScope.partner
          ? none
          : ref.watch(moneyEntriesProvider(query.range));
      final theirs = query.scope == MoneyScope.mine
          ? none
          : ref.watch(partnerEntriesProvider(query.range));
      return switch ((mine, theirs)) {
        (AsyncData(value: final a), AsyncData(value: final b)) => AsyncData(
          buildMoneyListItems(a, b),
        ),
        (AsyncError(:final error, :final stackTrace), _) ||
        (
          _,
          AsyncError(:final error, :final stackTrace),
        ) => AsyncError(error, stackTrace),
        _ => const AsyncLoading(),
      };
    });

/// Whether this user has recorded anything, and any spending — the two
/// flags the entry list's intro card needs. Null while loading. Derived,
/// so the list only rebuilds when a flag flips, not on every entry.
final moneyEntriesPresenceProvider =
    Provider.autoDispose<({bool any, bool anySpending})?>((ref) {
      final entries = ref.watch(moneyEntriesProvider(null)).valueOrNull;
      if (entries == null) return null;
      return (
        any: entries.isNotEmpty,
        anySpending: entries.any((entry) => entry.type == EntryType.spending),
      );
    });

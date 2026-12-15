import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/spacing.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/glass_theme.dart';
import '../../../shared/services/widget_service.dart';
import '../../../shared/widgets/glass_bottom_sheet.dart';
import '../../../shared/widgets/shake_widget.dart';
import '../../../shared/widgets/sheet_header.dart';
import '../../../shared/widgets/tinted_pill.dart';
import '../../auth/domain/auth_state.dart';
import '../../mindful/domain/inner_weather.dart';
import '../data/money_repository.dart';
import '../data/spending_mood_repository.dart';
import '../domain/budget_type.dart';
import '../domain/entry_type.dart';
import '../domain/entry_visibility.dart';
import '../domain/money_entry.dart';
import '../domain/money_partner.dart';
import '../domain/spending_mood.dart';
import 'add_money_sheet_widgets.dart';
import 'amount_input_formatter.dart';
import 'amount_keypad_slot.dart';
import 'money_partner_providers.dart';
import 'money_providers.dart';
import 'spending_mood_picker.dart';
import 'spending_type_picker.dart';
import 'visibility_picker.dart';

/// Bottom sheet to create or edit a money entry: type, amount, category,
/// note, category, spending type (which budgets it counts toward) and
/// date. See SPEC.md Money Flow Feature Add Money Sheet and the
/// bottom-sheet design rules.
///
/// Passing [entry] pre-fills the form and switches saving to an update;
/// [defaultType] picks the initial spending/income toggle for a new entry.
class AddMoneySheet extends ConsumerStatefulWidget
    implements OwnsKeyboardInset {
  const AddMoneySheet({
    this.defaultType = EntryType.spending,
    this.entry,
    super.key,
  });

  final EntryType defaultType;
  final MoneyEntry? entry;

  @override
  ConsumerState<AddMoneySheet> createState() => _AddMoneySheetState();
}

class _AddMoneySheetState extends ConsumerState<AddMoneySheet> {
  late EntryType _type;
  final _amountController = TextEditingController();
  final _amountShake = GlobalKey<ShakeWidgetState>();
  final _amountFocus = FocusNode();
  final _noteController = TextEditingController();
  final _noteFocus = FocusNode();
  late String _selectedCategory;
  BudgetType? _budgetPeriod;

  /// Null until picked: a new entry is then shared while linked, private
  /// otherwise — so nothing made before linking ever shows up.
  EntryVisibility? _visibility;

  /// Optional "need or want" and feeling — see [SpendingMoodPicker].
  SpendingNeed? _need;
  InnerWeather? _feeling;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _type = entry?.type ?? widget.defaultType;
    _selectedCategory = entry?.category ?? _categoriesFor(_type).first;
    _budgetPeriod = entry?.budgetPeriod;
    _visibility = entry?.visibility;
    if (entry != null) {
      final mood = ref.read(spendingMoodsProvider).valueOrNull?[entry.id];
      _need = mood?.need;
      _feeling = mood?.weather;
      _amountController.text = formatAmountForInput(entry.amount);
      _noteController.text = entry.note ?? '';
      _selectedDate = entry.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocus.dispose();
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  static List<String> _categoriesFor(EntryType type) =>
      type == EntryType.spending ? spendingCategories : incomeCategories;

  void _setType(EntryType type) {
    setState(() {
      _type = type;
      _selectedCategory = _categoriesFor(type).first;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(_selectedDate.year - 5),
      lastDate: DateTime.now(),
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() => _selectedDate = picked);
  }

  Future<void> _save() async {
    final amount = double.tryParse(
      ungroupDigits(_amountController.text.trim()),
    );
    if (amount == null || amount <= 0) {
      _amountShake.currentState?.shake();
      return;
    }

    setState(() => _isSaving = true);
    final now = DateTime.now();
    final note = _noteController.text.trim();
    // Period filters (EntryList, budget spending totals) compare against
    // a range ending at midnight, so a date left with the current
    // time-of-day (the default before the user ever opens the date
    // picker) would read as "after" that boundary and silently drop out
    // of every "today"/"this period" view.
    final date = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    // Income never counts against a budget, so it has no spending type.
    final budgetPeriod = _type == EntryType.spending ? _budgetPeriod : null;
    // Income is always private; only spending is shared with a partner.
    final visibility = _type == EntryType.spending
        ? _visibilityOrDefault(ref.read(moneyPartnerProvider).valueOrNull)
        : EntryVisibility.private;
    final existing = widget.entry;
    final entry = existing == null
        ? MoneyEntry(
            id: const Uuid().v4(),
            userId: ref.read(currentUserIdProvider),
            type: _type,
            amount: amount,
            category: _selectedCategory,
            note: note.isEmpty ? null : note,
            budgetPeriod: budgetPeriod,
            visibility: visibility,
            date: date,
            createdAt: now,
            updatedAt: now,
          )
        : existing.copyWith(
            type: _type,
            amount: amount,
            category: _selectedCategory,
            note: note.isEmpty ? null : note,
            budgetPeriod: budgetPeriod,
            visibility: visibility,
            date: date,
            updatedAt: now,
          );

    final repository = await ref.read(moneyRepositoryProvider.future);
    await (existing == null
        ? repository.createEntry(entry)
        : repository.updateEntry(entry));
    await refreshWidgetsBestEffort(
      () => ref.read(widgetServiceProvider.future),
    );
    await _saveMood(entry, hadMood: existing != null);
    ref.invalidate(moneyEntriesProvider);
    ref.invalidate(remainingBudgetProvider);

    if (!mounted) {
      return;
    }
    setState(() => _isSaving = false);
    Navigator.pop(context);
  }

  /// Saves the entry's need/feeling tags — or clears them (income, or
  /// both untagged on an edit). Best-effort: the entry itself is saved.
  Future<void> _saveMood(MoneyEntry entry, {required bool hadMood}) async {
    final spending = entry.type == EntryType.spending;
    final mood = SpendingMood(
      entryId: entry.id,
      userId: entry.userId,
      need: spending ? _need : null,
      weather: spending ? _feeling : null,
      updatedAt: DateTime.now().toUtc(),
    );
    if (mood.isEmpty && !hadMood) return;
    try {
      final repository = await ref.read(spendingMoodRepositoryProvider.future);
      await repository.save(mood);
      ref.invalidate(spendingMoodsProvider);
    } catch (error) {
      debugPrint('Saving spending mood failed: $error');
    }
  }

  EntryVisibility _visibilityOrDefault(MoneyPartner? partner) =>
      _visibility ??
      (partner == null ? EntryVisibility.private : EntryVisibility.shared);

  bool _tuckKeypadOnScroll(UserScrollNotification notification) {
    if (notification.direction != ScrollDirection.idle &&
        _amountFocus.hasFocus) {
      _amountFocus.unfocus();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final glass = Theme.of(context).extension<GlassTheme>()!;
    final partner = ref.watch(moneyPartnerProvider).valueOrNull;
    final activeColor = _type == EntryType.spending
        ? glass.moneySpending
        : glass.moneyAccent;
    final currency = ref.watch(budgetCurrencyProvider).valueOrNull ?? 'IDR';
    final l10n = context.l10n;
    // Header, Save and the keypad stay put; only the form scrolls, so the
    // keypad is always fully on screen however tall the form gets.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetHeader(
          title: widget.entry == null
              ? l10n.moneyAddEntryTitle
              : l10n.moneyEditEntryTitle,
          onClose: () => Navigator.pop(context),
        ),
        const SizedBox(height: Spacing.md),
        Flexible(
          // Scrolling the form tucks the keypad away, so on a phone the rest
          // of the form (type, mood, date…) gets the room; tapping the
          // amount brings it back.
          child: NotificationListener<UserScrollNotification>(
            onNotification: _tuckKeypadOnScroll,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  TypeToggleRow(type: _type, onChanged: _setType),
                  const SizedBox(height: Spacing.lg),
                  AmountField(
                    shakeKey: _amountShake,
                    controller: _amountController,
                    focusNode: _amountFocus,
                    currency: currency,
                  ),
                  // Right under the amount: the keypad's Next key jumps here.
                  TextField(
                    controller: _noteController,
                    focusNode: _noteFocus,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: l10n.moneyNoteHint,
                      hintStyle: TextStyle(color: glass.textHint, fontSize: 14),
                      border: InputBorder.none,
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  Text(
                    l10n.moneyCategoryHeading,
                    style: TextStyle(color: glass.textHint, fontSize: 12),
                  ),
                  const SizedBox(height: Spacing.sm),
                  CategoryWrap(
                    categories: _categoriesFor(_type),
                    selected: _selectedCategory,
                    activeColor: activeColor,
                    onChanged: (category) =>
                        setState(() => _selectedCategory = category),
                  ),
                  if (_type == EntryType.spending) ...[
                    const SizedBox(height: Spacing.md),
                    SpendingTypePicker(
                      selected: _budgetPeriod,
                      onChanged: (period) =>
                          setState(() => _budgetPeriod = period),
                    ),
                    const SizedBox(height: Spacing.md),
                    SpendingMoodPicker(
                      need: _need,
                      weather: _feeling,
                      onNeed: (need) => setState(() => _need = need),
                      onWeather: (weather) =>
                          setState(() => _feeling = weather),
                    ),
                    if (partner != null) ...[
                      const SizedBox(height: Spacing.md),
                      VisibilityPicker(
                        selected: _visibilityOrDefault(partner),
                        partnerName: partner.firstName,
                        onChanged: (visibility) =>
                            setState(() => _visibility = visibility),
                      ),
                    ],
                  ],
                  const SizedBox(height: Spacing.sm),
                  DateRow(date: _selectedDate, onTap: _pickDate),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        SizedBox(
          width: double.infinity,
          child: _isSaving
              ? const Center(child: CircularProgressIndicator())
              : TintedPill(
                  label: widget.entry != null
                      ? l10n.moneySaveChanges
                      : l10n.commonSave,
                  color: activeColor,
                  onTap: _save,
                ),
        ),
        AmountKeypadSlot(
          focusNode: _amountFocus,
          controller: _amountController,
          onNext: _noteFocus.requestFocus,
        ),
      ],
    );
  }
}

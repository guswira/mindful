// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Mindful';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClose => 'Close';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonPageLoadFailed =>
      'Couldn\'t load this page. Check your connection.';

  @override
  String get commonDone => 'Done';

  @override
  String get commonViewAll => 'view all';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonArchive => 'Archive';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageSystem => 'System default';

  @override
  String settingsLanguageSystemWithCurrent(String language) {
    return 'System default ($language)';
  }

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameBahasa => 'Bahasa Indonesia';

  @override
  String get aiErrorNotFood => 'Couldn\'t identify food. Try a clearer photo.';

  @override
  String get aiErrorNoConnection => 'No connection. Check your internet.';

  @override
  String get aiErrorTimeout => 'Request timed out. Try again.';

  @override
  String get aiErrorCompressFailed => 'Failed to compress image';

  @override
  String get aiNotifAnalyzingBody => 'Analyzing your food…';

  @override
  String aiNotifRetryingBody(int attempt, int maxAttempts) {
    return 'Google\'s servers are busy — retrying (attempt $attempt/$maxAttempts)…';
  }

  @override
  String aiActivityRetrying(String task, int attempt, int maxAttempts) {
    return '$task · attempt $attempt/$maxAttempts';
  }

  @override
  String get aiActivityFoodReady => 'Food result ready — tap to view';

  @override
  String get aiActivityAdviceReady => 'Spending advice ready — tap to view';

  @override
  String get aiScanInProgress =>
      'Still analyzing your last photo — it\'s shown at the top of the screen.';

  @override
  String get aiScanSaved => 'Scan saved!';

  @override
  String get aiMainIngredients => 'Main ingredients';

  @override
  String get aiResultDisclaimer =>
      'AI estimates may vary based on portion size, preparation method, and ingredients.';

  @override
  String get aiLowConfidenceWarning =>
      'Low confidence — try a clearer, closer photo.';

  @override
  String get aiDismiss => 'Dismiss';

  @override
  String get aiDiscard => 'Discard';

  @override
  String get aiSaveScan => 'Save scan';

  @override
  String get aiMacroProtein => 'Protein';

  @override
  String get aiMacroCarbs => 'Carbs';

  @override
  String get aiMacroFat => 'Fat';

  @override
  String get aiMacroFiber => 'Fiber';

  @override
  String get aiConfidenceHigh => 'Confident';

  @override
  String get aiConfidenceLow => 'Uncertain';

  @override
  String get aiConfidenceMedium => 'Estimate';

  @override
  String get aiCaloriesUnit => 'calories';

  @override
  String get aiPerServing => 'per serving';

  @override
  String get aiAnalyzingTitle => 'Analyzing your food...';

  @override
  String get aiExperimentalTitle => 'Experimental AI Features';

  @override
  String get aiExperimentalBody =>
      'AI estimates may not be accurate. Use as a guide only — not medical advice.';

  @override
  String get aiFoodCheckerTitle => 'Food Calorie Checker';

  @override
  String get aiChooseFromGallery => 'Choose from gallery';

  @override
  String get aiUnknownFood => 'Unknown food';

  @override
  String get aiKcal => 'kcal';

  @override
  String get aiRecentScans => 'Recent scans';

  @override
  String get aiNoScansYet => 'No scans yet. Try scanning your next meal!';

  @override
  String get aiLoadScansFailed => 'Couldn\'t load scans';

  @override
  String get geminiErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get geminiErrorInvalidKey =>
      'Invalid Gemini API key. Check GEMINI_API_KEY in .env.';

  @override
  String get geminiErrorBusy =>
      'Google\'s AI service is busy right now. Try again in a moment.';

  @override
  String get geminiErrorQuota =>
      'You\'ve hit the AI usage limit. Try again later.';

  @override
  String get geminiErrorModelUnavailable =>
      'AI model unavailable. The app may need updating.';

  @override
  String get geminiErrorPermissionDenied =>
      'AI access denied. Check your API key\'s permissions.';

  @override
  String get geminiErrorGeneric => 'AI service error. Try again later.';

  @override
  String get notifBudgetResetTitle => 'New month, new budget';

  @override
  String get notifBudgetResetBody => 'Your budget has reset.';

  @override
  String get notifBudgetChannelName => 'Budget reminders';

  @override
  String get notifBudgetChannelDescription => 'Monthly budget reset reminder';

  @override
  String get notifTestTitle => 'Test notification';

  @override
  String get notifTestBody =>
      'If you see this, notification delivery works on this device.';

  @override
  String get notifDebugChannelName => 'Debug test notifications';

  @override
  String get notifDebugChannelDescription =>
      'A manually triggered test notification, from Settings';

  @override
  String get notifJournalMorningTitle => 'Good morning';

  @override
  String get notifJournalMorningBody => 'Time to write in your journal';

  @override
  String get notifJournalEveningTitle => 'How was your day?';

  @override
  String get notifJournalEveningBody => 'Write it down';

  @override
  String get notifJournalChannelName => 'Journal reminders';

  @override
  String get notifJournalChannelDescription => 'Daily journaling reminders';

  @override
  String notifHabitBody(String habitName) {
    return 'Time for $habitName';
  }

  @override
  String get notifHabitChannelName => 'Habit reminders';

  @override
  String get notifHabitChannelDescription =>
      'Reminders to complete your habits';

  @override
  String get notifTaskChannelName => 'Task reminders';

  @override
  String get notifTaskChannelDescription =>
      'Reminders for tasks with a due date';

  @override
  String get notifTaskMarkDone => 'Mark done';

  @override
  String get notifFoodScanProgressTitle => 'Analyzing your food…';

  @override
  String get notifFoodScanProgressChannelName => 'Food scan progress';

  @override
  String get notifFoodScanProgressChannelDescription =>
      'Shows while a food photo is being analyzed';

  @override
  String get notifFoodScanFailedTitle => 'Food scan failed';

  @override
  String get notifFoodScanResultChannelName => 'Food scan result';

  @override
  String get notifFoodScanResultChannelDescription =>
      'A food scan that failed after retrying';

  @override
  String get shortcutNewJournal => 'New Journal';

  @override
  String get shortcutNewTask => 'New Task';

  @override
  String get shortcutNewHabit => 'New Habit';

  @override
  String get shortcutAddMoney => 'Add Money';

  @override
  String get shortcutScanFood => 'Scan Food';

  @override
  String get widgetLabelTasks => 'Todo';

  @override
  String get widgetLabelHabits => 'Routines';

  @override
  String get widgetLabelShowMe => 'Show me:';

  @override
  String get widgetChooseTasks => 'Todo';

  @override
  String get widgetChooseHabits => 'Routines';

  @override
  String get widgetTodaySpending => 'Today\'s spending';

  @override
  String get widgetRoutineDone => 'Done';

  @override
  String get widgetRoutinesAllDone => 'All done';

  @override
  String get widgetNoRoutines => 'No routines yet';

  @override
  String widgetDoneCount(int done, int total) {
    return '$done/$total done';
  }

  @override
  String widgetRemaining(int count) {
    return '$count remaining';
  }

  @override
  String get habitWeekdayMon => 'Mon';

  @override
  String get habitWeekdayTue => 'Tue';

  @override
  String get habitWeekdayWed => 'Wed';

  @override
  String get habitWeekdayThu => 'Thu';

  @override
  String get habitWeekdayFri => 'Fri';

  @override
  String get habitWeekdaySat => 'Sat';

  @override
  String get habitWeekdaySun => 'Sun';

  @override
  String get habitRepeatOn => 'Repeat on';

  @override
  String get habitCurrentStreak => 'Current streak';

  @override
  String get habitLongestStreak => 'Longest streak';

  @override
  String habitSavedLocallySyncFailed(String error) {
    return 'Saved locally — sync failed: $error';
  }

  @override
  String get habitEditTitle => 'Edit habit';

  @override
  String get habitBuildNewTitle => 'Build new habit';

  @override
  String get habitSectionIcon => 'Icon';

  @override
  String get habitSectionColor => 'Color';

  @override
  String get habitSectionReminder => 'Reminder';

  @override
  String get habitSectionCustomActions => 'Custom actions';

  @override
  String get habitCustomActionsHint => 'Optional — e.g. Gym, Run, Walk';

  @override
  String get habitCustomActionsEmptyHint =>
      'Leave empty for a single Done button';

  @override
  String get habitSaveChanges => 'Save changes';

  @override
  String get habitAddHabit => 'Add habit';

  @override
  String get habitFallbackTitle => 'Habit';

  @override
  String habitLoadError(String error) {
    return 'Could not load habit: $error';
  }

  @override
  String get habitNameHint => 'Habit name...';

  @override
  String get habitIntroTitle => 'Routines repeat every day';

  @override
  String get habitIntroBody =>
      'Pick a small habit — a walk, water, reading — and check it off daily. Mindful tracks your streak and can remind you on the days you choose.';

  @override
  String get habitIntroAction => 'Add routine';

  @override
  String habitSyncFailed(String name, String error) {
    return 'Could not sync \"$name\": $error';
  }

  @override
  String get habitArchiveConfirmTitle => 'Archive habit?';

  @override
  String habitArchiveConfirmBody(String name) {
    return '\"$name\" will be hidden from today\'s list. Find it under Archived in Routines.';
  }

  @override
  String get habitDeleteConfirmTitle => 'Delete habit?';

  @override
  String habitDeleteConfirmBody(String name) {
    return '\"$name\" and its history will be removed.';
  }

  @override
  String get habitTabTitle => 'Routines';

  @override
  String habitLoadListError(String error) {
    return 'Could not load habits: $error';
  }

  @override
  String get habitAddAction => '+ Add action';

  @override
  String get planTabTitle => 'Tasks & Routines';

  @override
  String get taskConvertToRoutine => 'Convert to routine';

  @override
  String get habitConvertTitle => 'Convert to routine';

  @override
  String habitConvertHint(String name) {
    return '\"$name\" will be removed from your tasks once this routine is saved.';
  }

  @override
  String get habitConvertSave => 'Save routine';

  @override
  String habitArchivedLink(int count) {
    return 'Archived ($count)';
  }

  @override
  String get habitArchivedTitle => 'Archived routines';

  @override
  String get habitArchivedHint =>
      'Hidden from today\'s list, history kept. Restore one to track it again.';

  @override
  String get habitArchivedEmpty => 'No archived routines';

  @override
  String get habitRestore => 'Restore';

  @override
  String get habitActionSummaryTitle => 'Actions this month';

  @override
  String habitActionSummaryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String get habitDayLoggedAs => 'Logged as';

  @override
  String get habitDayChangeTo => 'Change to';

  @override
  String get habitDayNotDone => 'Not done';

  @override
  String get habitActionRemoved => 'Removed action';

  @override
  String get habitSectionTags => 'Tags';

  @override
  String get habitTagsHint =>
      'Optional — e.g. Heavy, Easy. Add them to any day from the routine\'s calendar.';

  @override
  String get habitAddTag => '+ Add tag';

  @override
  String get habitDayTags => 'Tags';

  @override
  String get habitTagSummaryTitle => 'Tags this month';

  @override
  String habitTagTimes(String label, int count) {
    return '$label ×$count';
  }

  @override
  String habitTagCount(int count) {
    return '×$count';
  }

  @override
  String habitTagDecrease(String label) {
    return 'Less $label';
  }

  @override
  String habitTagIncrease(String label) {
    return 'More $label';
  }

  @override
  String get taskGroupUpcoming => 'Upcoming';

  @override
  String get taskGroupNoDate => 'No date';

  @override
  String get taskIntroTitle => 'Clear your head, one task at a time';

  @override
  String get taskIntroBody =>
      'Jot down what needs doing, give it a due date or a reminder, and break bigger jobs into subtasks. Today\'s tasks also show on your home screen.';

  @override
  String get taskIntroAction => 'Add task';

  @override
  String get taskAllDone => 'All caught up. Anything else on your mind?';

  @override
  String taskCompletedSection(int count) {
    return 'Completed ($count)';
  }

  @override
  String taskSyncFailed(String name, String error) {
    return 'Could not sync \"$name\": $error';
  }

  @override
  String get taskTabTitle => 'Todo';

  @override
  String get taskAddTask => 'Add task';

  @override
  String taskLoadListError(String error) {
    return 'Could not load tasks: $error';
  }

  @override
  String get taskAdded => 'Task added';

  @override
  String get taskUndo => 'Undo';

  @override
  String get taskSheetTitle => 'What to do';

  @override
  String get taskAddDueDate => 'Add due date';

  @override
  String get taskAddReminder => 'Add reminder';

  @override
  String get taskSaveChanges => 'Save changes';

  @override
  String get taskNameHint => 'What needs to be done?';

  @override
  String get taskAddSubtasks => 'Add subtasks';

  @override
  String get taskAddSubtask => '+ Add subtask';

  @override
  String get taskSubtaskHint => 'Subtask...';

  @override
  String get taskSubtasks => 'Subtasks';

  @override
  String taskLoadError(String error) {
    return 'Could not load task: $error';
  }

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get detailSelectHint =>
      'Pick a task or routine to see its details here';

  @override
  String get taskMarkAsDone => 'Mark as done';

  @override
  String get taskDeleteConfirmTitle => 'Delete task';

  @override
  String taskDeleteConfirmBody(String name) {
    return '\"$name\" will be removed.';
  }

  @override
  String get homeSettingsTooltip => 'Settings';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String homeGreetingMorningName(String name) {
    return 'Good morning, $name';
  }

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String homeGreetingAfternoonName(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String homeGreetingEveningName(String name) {
    return 'Good evening, $name';
  }

  @override
  String get homeSectionTodayTasks => 'Today\'s Todo';

  @override
  String get homeJournalPlanTitle => 'Write today\'s plan';

  @override
  String get homeJournalPlanSubtitle => 'Outline your goals for a focused day.';

  @override
  String get homeJournalPlanAction => 'Start';

  @override
  String get homeJournalReflectTitle => 'Review today';

  @override
  String get homeJournalReflectSubtitle =>
      'Reflect on your day\'s accomplishments.';

  @override
  String get homeJournalReflectAction => 'Review';

  @override
  String get homeJournalGratitudeTitle => 'Gratitude journal';

  @override
  String get homeJournalGratitudeSubtitle =>
      'Note something you\'re thankful for today.';

  @override
  String get homeJournalGratitudeAction => 'Write';

  @override
  String get homeTasksEmpty => 'What needs to be done today?';

  @override
  String homeSyncFailed(String name, String error) {
    return 'Could not sync \"$name\": $error';
  }

  @override
  String get homeHabitsAllDone => 'All done!';

  @override
  String get homeBeMindfulIntro =>
      'Mindful helps you slow down and live with intention — routines, tasks, money, food, breathing and journaling, all in one calm place. Try them one by one:';

  @override
  String get homeBuildFirstRoutine => 'Build your first routine';

  @override
  String get homeBuildFirstRoutineSubtitle =>
      'Small daily habits add up over time.';

  @override
  String get homeBuildFirstRoutineAction => 'Build';

  @override
  String get homeMindfulSpendingTitle => 'Mindful with spending';

  @override
  String get homeMindfulSpendingSubtitle =>
      'Record your spending to see where your money goes.';

  @override
  String get homeMindfulSpendingAction => 'Record';

  @override
  String get homeMindfulTaskTitle => 'Mindful with your time';

  @override
  String get homeMindfulTaskSubtitle =>
      'Add a task so nothing slips through today.';

  @override
  String get homeMindfulTaskAction => 'Add';

  @override
  String get homeMindfulFoodTitle => 'Mindful with the food you eat';

  @override
  String get homeMindfulFoodSubtitle =>
      'Snap a meal and let AI estimate its nutrition.';

  @override
  String get homeMindfulFoodAction => 'Scan';

  @override
  String get homeMindfulBreathingStepTitle => 'Mindful breathing';

  @override
  String get homeMindfulBreathingStepSubtitle =>
      'Take a minute for a guided breath.';

  @override
  String get homeMindfulBreathingStepAction => 'Breathe';

  @override
  String get homeMindfulJournalTitle => 'Mindful with your thoughts';

  @override
  String get homeMindfulJournalSubtitle => 'Write your first journal entry.';

  @override
  String get homeMindfulJournalAction => 'Write';

  @override
  String get homeMindfulBudgetTitle => 'Mindful with your budget';

  @override
  String get homeMindfulBudgetSubtitle =>
      'Set a budget and see what\'s left each day.';

  @override
  String get homeMindfulBudgetAction => 'Set';

  @override
  String get homeUnsyncedBanner => 'Some changes haven\'t synced yet';

  @override
  String get authSignInWithGoogle => 'Sign in with Google';

  @override
  String authSignInFailed(String error) {
    return 'Sign in failed: $error';
  }

  @override
  String get journalSearchHint => 'Search entries';

  @override
  String get journalEmpty => 'No entries yet';

  @override
  String get journalPhotoCamera => 'Camera';

  @override
  String get journalPhotoGallery => 'Gallery';

  @override
  String get journalTitleHint => 'Title...';

  @override
  String get journalDeleteEntry => 'Delete entry';

  @override
  String get journalAddSheetTitle => 'What\'s going on';

  @override
  String get journalSaveEntry => 'Save entry';

  @override
  String get journalDeleteConfirmTitle => 'Delete entry?';

  @override
  String get journalDeleteConfirmBody =>
      'This removes the entry and its photos from Supabase.';

  @override
  String get moneyAddEntryTitle => 'New entry';

  @override
  String get moneyEditEntryTitle => 'Edit entry';

  @override
  String get moneyCategoryHeading => 'Category';

  @override
  String get moneySpendingTypeHeading => 'Spending type';

  @override
  String get moneySpendingTypeEveryday => 'Everyday';

  @override
  String get moneySpendingTypeWeekly => 'Weekly bill';

  @override
  String get moneySpendingTypeMonthly => 'Monthly bill';

  @override
  String get moneySpendingTypeYearly => 'Yearly bill';

  @override
  String get moneySpendingTypeEverydayHint => 'Counts toward every budget.';

  @override
  String get moneySpendingTypeWeeklyHint =>
      'Skips your daily budget. Counts toward weekly, monthly and yearly.';

  @override
  String get moneySpendingTypeMonthlyHint =>
      'Skips your daily and weekly budgets. Counts toward monthly and yearly.';

  @override
  String get moneySpendingTypeYearlyHint =>
      'Only counts toward your yearly budget.';

  @override
  String get moneyNoteHint => 'Add a note...';

  @override
  String get moneySaveChanges => 'Save changes';

  @override
  String get moneyTypeToggleSpending => 'Spending';

  @override
  String get moneyTypeToggleIncome => 'Income';

  @override
  String get moneyKeypadBackspace => 'Delete';

  @override
  String get moneyKeypadNext => 'Next';

  @override
  String get moneyDateChange => 'Change';

  @override
  String get moneyTypeSpending => 'Spending';

  @override
  String get moneyTypeIncome => 'Income';

  @override
  String get moneyBudgetMonthly => 'Monthly';

  @override
  String get moneyBudgetDaily => 'Daily';

  @override
  String get moneyBudgetWeekly => 'Weekly';

  @override
  String get moneyBudgetYearly => 'Yearly';

  @override
  String get moneyBudgetSettingsTitle => 'Budget settings';

  @override
  String get moneyMonthlyBudget => 'Monthly budget';

  @override
  String get moneyDailyBudget => 'Daily budget';

  @override
  String get moneyWeeklyBudget => 'Weekly budget';

  @override
  String get moneyYearlyBudget => 'Yearly budget';

  @override
  String get moneySaveMonthly => 'Save monthly';

  @override
  String get moneySaveDaily => 'Save daily';

  @override
  String get moneySaveWeekly => 'Save weekly';

  @override
  String get moneySaveYearly => 'Save yearly';

  @override
  String get moneyDeleteEntryTitle => 'Delete entry';

  @override
  String moneyDeleteEntryBody(String category) {
    return '\"$category\" will be removed.';
  }

  @override
  String get moneyTabTitle => 'Money';

  @override
  String get moneyBudgetIntroTitle => 'Set a budget';

  @override
  String get moneyBudgetIntroBody =>
      'Choose a daily, weekly, monthly or yearly amount. Mindful shows what\'s left as you spend, so you know where you stand before the period runs out.';

  @override
  String get moneySetBudget => 'Set budget';

  @override
  String moneyBudgetShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String get moneyBudgetShowLess => 'Show less';

  @override
  String get moneyBudgetHeading => 'Budget';

  @override
  String get moneyBudgetSettingsTooltip => 'Budget settings';

  @override
  String moneyBudgetOf(String currency, String amount) {
    return 'of $currency $amount';
  }

  @override
  String get moneyBudgetUntouched => 'Nothing spent yet';

  @override
  String get moneyGaugeOver => 'Over';

  @override
  String moneyAmountLeft(String currency, String amount) {
    return '$currency $amount left';
  }

  @override
  String get moneyPeriodThisWeek => 'This Week';

  @override
  String get moneyPeriodThisMonth => 'This Month';

  @override
  String get moneyPeriodAll => 'All';

  @override
  String get moneyNoEntriesInPeriod => 'No entries in this period';

  @override
  String get moneySpendingIntroTitle => 'Record your spending';

  @override
  String get moneySpendingIntroBody =>
      'Log what you spend and earn in a few taps. Mindful groups it by day and category, so you can see where your money really goes.';

  @override
  String get moneySpendingIntroAction => 'Record spending';

  @override
  String get moneyRecapTitle => 'Recap';

  @override
  String get moneyRecapNoSpending => 'No spending this month';

  @override
  String get moneyRecapHistory => 'Previous months';

  @override
  String get moneyRecapHistoryTitle => 'Cashflow history';

  @override
  String get moneyRecapDayHint => 'Tap a day to see what you spent';

  @override
  String moneyRecapDaySpent(String date, String amount) {
    return '$date: spent $amount';
  }

  @override
  String moneyRecapDayEmpty(String date) {
    return '$date: no spending';
  }

  @override
  String get moneyPartnerButton => 'Linked partner';

  @override
  String get moneyLinkTitle => 'Link a partner';

  @override
  String get moneyLinkIntro =>
      'Link with one other account to see each other\'s shared spending and spend from the same budgets. Private spending stays yours.';

  @override
  String get moneyLinkShowCode => 'My code';

  @override
  String get moneyLinkScanCode => 'Scan code';

  @override
  String get moneyLinkShowHint =>
      'On your partner\'s phone: Money → Link a partner → Scan code, then point it at this.';

  @override
  String get moneyLinkWaiting => 'Waiting for your partner to scan…';

  @override
  String get moneyLinkValidFor => 'Valid for 10 minutes';

  @override
  String get moneyLinkExpired => 'This code has expired.';

  @override
  String get moneyLinkNewCode => 'New code';

  @override
  String get moneyLinkCodeError =>
      'Couldn\'t create a code. Check your connection and try again.';

  @override
  String get moneyLinkScanHint => 'Point the camera at your partner\'s code.';

  @override
  String get moneyLinkCameraError =>
      'Camera unavailable — type the code instead.';

  @override
  String get moneyLinkTypeHint => 'Or type the code (A1B2-C3D4)';

  @override
  String get moneyLinkButton => 'Link';

  @override
  String moneyLinkLinked(String name) {
    return 'Linked with $name';
  }

  @override
  String get moneyLinkErrorInvalid =>
      'That code is wrong or has expired. Ask for a new one.';

  @override
  String get moneyLinkErrorOwn =>
      'That\'s your own code — scan your partner\'s phone.';

  @override
  String get moneyLinkErrorAlreadyLinked =>
      'One of you is already linked with someone. Unlink first.';

  @override
  String get moneyLinkErrorUnknown =>
      'Couldn\'t link right now. Check your connection and try again.';

  @override
  String moneyPartnerSince(String date) {
    return 'Linked since $date';
  }

  @override
  String get moneyPartnerExplain =>
      'You see each other\'s shared spending, and it counts toward both your budgets. Private spending and income stay yours.';

  @override
  String get moneyPartnerUnlink => 'Unlink';

  @override
  String moneyPartnerUnlinkTitle(String name) {
    return 'Unlink $name?';
  }

  @override
  String get moneyPartnerUnlinkBody =>
      'You\'ll stop seeing each other\'s spending, and theirs stops counting toward your budgets. Nothing is deleted.';

  @override
  String get moneyPartnerUnlinked => 'Unlinked';

  @override
  String get moneyPartnerUnlinkError =>
      'Couldn\'t unlink. Check your connection and try again.';

  @override
  String get moneyVisibilityHeading => 'Who sees it';

  @override
  String moneyVisibilityShared(String name) {
    return 'Shared with $name';
  }

  @override
  String get moneyVisibilityPrivate => 'Private';

  @override
  String moneyVisibilitySharedHint(String name) {
    return '$name sees it, and it counts toward both your budgets.';
  }

  @override
  String get moneyVisibilityPrivateHint => 'Only you see it.';

  @override
  String get moneyVisibilitySharedTag => 'Shared';

  @override
  String get moneyScopeTogether => 'Together';

  @override
  String get moneyScopeMine => 'You';

  @override
  String moneyTogetherTitle(String name) {
    return 'With $name · this month';
  }

  @override
  String get moneyTogetherYou => 'You';

  @override
  String moneyTogetherPartner(String name) {
    return '$name (shared)';
  }

  @override
  String get moneyTogetherTotal => 'Together';

  @override
  String moneyEntryAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get moneyRecapNet => 'Net';

  @override
  String moneyRecapTopCategory(String category) {
    return 'Top category: $category';
  }

  @override
  String get moneyMonthlyRemaining => 'Monthly remaining';

  @override
  String get moneyDailyRemaining => 'Daily remaining';

  @override
  String get moneyWeeklyRemaining => 'Weekly remaining';

  @override
  String get moneyYearlyRemaining => 'Yearly remaining';

  @override
  String get moneyCategoryFood => 'Food';

  @override
  String get moneyCategoryTransport => 'Transport';

  @override
  String get moneyCategoryShopping => 'Shopping';

  @override
  String get moneyCategoryHealth => 'Health';

  @override
  String get moneyCategoryEntertainment => 'Entertainment';

  @override
  String get moneyCategoryBills => 'Bills';

  @override
  String get moneyCategoryEducation => 'Education';

  @override
  String get moneyCategoryTravel => 'Travel';

  @override
  String get moneyCategoryOther => 'Other';

  @override
  String get moneyCategorySalary => 'Salary';

  @override
  String get moneyCategoryFreelance => 'Freelance';

  @override
  String get moneyCategoryInvestment => 'Investment';

  @override
  String get moneyCategoryGift => 'Gift';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSignedInFallback => 'Signed in';

  @override
  String settingsSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsMorningReminderTitle => 'Morning journal reminder';

  @override
  String get settingsMorningReminderTime => '8:00 AM';

  @override
  String get settingsEveningReminderTitle => 'Evening journal reminder';

  @override
  String get settingsEveningReminderTime => '10:00 PM';

  @override
  String settingsRemindersLoadError(String error) {
    return 'Couldn\'t load reminders: $error';
  }

  @override
  String settingsDriveConnectError(String error) {
    return 'Could not connect Drive: $error';
  }

  @override
  String get settingsDriveDisconnectTitle => 'Disconnect Drive?';

  @override
  String get settingsDriveDisconnectBody =>
      'Backups already saved to Drive are left as-is. You can reconnect and back up again at any time.';

  @override
  String get settingsDriveDisconnect => 'Disconnect';

  @override
  String get settingsBackupComplete => 'Backup complete';

  @override
  String settingsBackupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String get settingsDriveBackupTitle => 'Drive backup';

  @override
  String settingsDriveStatusLoadError(String error) {
    return 'Couldn\'t load Drive status: $error';
  }

  @override
  String get settingsConnectDrive => 'Connect Google Drive';

  @override
  String get settingsNoBackupsYet => 'No backups yet';

  @override
  String settingsLastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String settingsPendingRecords(int count) {
    return '$count record(s) not yet backed up';
  }

  @override
  String get settingsBackUpNow => 'Back up now';

  @override
  String get settingsDisconnectDrive => 'Disconnect Drive';

  @override
  String get settingsAutoBackupTitle => 'Auto-backup monthly';

  @override
  String get settingsAutoBackupSubtitle =>
      'Runs silently on the 1st of each month';

  @override
  String settingsListBackupsError(String error) {
    return 'Could not list backups: $error';
  }

  @override
  String get settingsNoBackupsFound => 'No backups found on Drive';

  @override
  String settingsReadBackupError(String error) {
    return 'Could not read backup: $error';
  }

  @override
  String settingsImportTitle(String month) {
    return 'Import $month backup?';
  }

  @override
  String settingsImportBody(int journals, int habits, int logs, int tasks) {
    return '$journals journals, $habits habits, $logs logs, $tasks tasks.\n\nThis will add data from the selected backup. Existing data will not be deleted or overwritten.';
  }

  @override
  String get settingsImport => 'Import';

  @override
  String get settingsImporting => 'Importing…';

  @override
  String get settingsImportCompleteTitle => 'Import complete';

  @override
  String settingsImportCompleteBody(
    int journals,
    int habits,
    int logs,
    int tasks,
    int money,
    int skipped,
  ) {
    return 'Added $journals journals, $habits habits, $logs logs, $tasks tasks, $money money entries.\nSkipped $skipped already-existing record(s).';
  }

  @override
  String settingsImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get settingsDriveRestoreTitle => 'Drive restore';

  @override
  String get settingsImportFromDrive => 'Import from Drive';

  @override
  String get settingsDebugTitle => 'Debug';

  @override
  String settingsDebugTestScheduled(String time) {
    return 'Test notification scheduled for $time. Leave the app — you don\'t need to keep it open.';
  }

  @override
  String settingsDebugTestError(String error) {
    return 'Could not schedule test notification: $error';
  }

  @override
  String get settingsDebugScheduling => 'Scheduling…';

  @override
  String get settingsDebugScheduleTest => 'Schedule test notification (5 min)';

  @override
  String get navHome => 'Home';

  @override
  String get navTasks => 'Tasks & Routines';

  @override
  String get navJournal => 'Mindfulness';

  @override
  String get navMoney => 'Money';

  @override
  String get navAi => 'AI Lab';

  @override
  String get writeButtonLabel => 'Write';

  @override
  String get writeNewJournalEntry => 'Write journal';

  @override
  String get writeNewTask => 'Do new task';

  @override
  String get writeNewHabit => 'Build new routine';

  @override
  String get writeNewMoneyEntry => 'Record spending';

  @override
  String get writeTodayPlan => 'Write today\'s plan';

  @override
  String get writeReviewToday => 'Review today';

  @override
  String get writeGratitude => 'Gratitude journal';

  @override
  String get writeAddSpending => 'Add spending';

  @override
  String get writeAddIncome => 'Add income';

  @override
  String get budgetCardAddSpending => 'Add spending';

  @override
  String get budgetCardAddIncome => 'Add income';

  @override
  String get sharedUnsyncedLabel => 'Not synced yet';

  @override
  String get moneyAdviceButton => 'AI advice';

  @override
  String get moneyAdviceTitle => 'AI spending advice';

  @override
  String get moneyAdviceLoading => 'Looking at your spending...';

  @override
  String get moneyAdviceSummary => 'Overview';

  @override
  String get moneyAdviceInsights => 'Where your money goes';

  @override
  String get moneyAdviceTips => 'How to save';

  @override
  String get moneyAdviceNoEntries =>
      'Add some spending or income first to get advice.';

  @override
  String get moneyAdviceUnreadable =>
      'Couldn\'t read the AI\'s advice. Try again.';

  @override
  String get moneyAdviceDisclaimer =>
      'Experimental AI advice. Use as a guide only, not financial advice.';

  @override
  String moneyAdvicePrompt(String data) {
    return 'You are a friendly personal finance advisor. Below is a summary of the user\'s recorded spending and income.\n\n$data\n\nAnalyze where most of their spending comes from, and how they can save and optimize it. Bills (weekly, monthly or yearly) are planned fixed costs; everyday spending is the flexible part, so aim most saving tips at everyday spending and treat bills as things to review or renegotiate, not cut day to day. If budgets are listed, say how the spending compares to them, using the amount counted toward each budget. If a partner is linked, their shared spending counts toward the user\'s budgets too: account for it, and where it fits, give a tip about spending together; never blame the partner. Advice is for the user, so don\'t tell them how to handle the partner\'s private finances.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly these keys:\n\"summary\": a string of two or three sentences on the overall picture,\n\"spendingInsights\": an array of 2 to 4 strings, each about one top spending category, with its amount and share of total spending,\n\"savingTips\": an array of 3 to 5 strings, each a concrete, actionable tip to save or optimize spending, specific to this data.';
  }

  @override
  String get notifMoneyAdviceProgressTitle => 'Preparing your spending advice…';

  @override
  String get notifMoneyAdviceProgressChannelName => 'AI advice progress';

  @override
  String get notifMoneyAdviceProgressChannelDescription =>
      'Shows while AI is working on your spending advice';

  @override
  String get notifMoneyAdviceFailedTitle => 'Spending advice failed';

  @override
  String get notifMoneyAdviceResultChannelName => 'AI advice result';

  @override
  String get notifMoneyAdviceResultChannelDescription =>
      'Spending advice that failed after retrying';

  @override
  String get moneyAdviceInProgress =>
      'Still working on your advice — it\'s shown at the top of the screen.';

  @override
  String recapBannerTitle(String month) {
    return 'Your $month recap is ready';
  }

  @override
  String recapBannerTitleSoFar(String month) {
    return '$month is almost over — see your recap';
  }

  @override
  String get recapBannerSubtitle =>
      'Routines, tasks, cashflow and AI at a glance';

  @override
  String get recapClose => 'Close recap';

  @override
  String get recapLoadError => 'Couldn\'t load your recap. Try again later.';

  @override
  String get recapDone => 'Done';

  @override
  String recapIntroTitle(String month) {
    return 'Your $month';
  }

  @override
  String recapIntroSoFarTitle(String month) {
    return 'Your $month so far';
  }

  @override
  String get recapIntroLabel => 'monthly recap';

  @override
  String get recapIntroMotivation =>
      'Every small step you took this month counted. Let\'s look back at them together.';

  @override
  String get recapTapHint => 'Tap to continue';

  @override
  String get recapRoutinesTitle => 'Routines';

  @override
  String get recapRoutinesHeroLabel => 'routine check-ins';

  @override
  String get recapStatCompletion => 'Completion';

  @override
  String get recapStatPerfectDays => 'Perfect days';

  @override
  String get recapStatLongestStreak => 'Longest streak';

  @override
  String get recapStatTopRoutine => 'Top routine';

  @override
  String recapPercent(int percent) {
    return '$percent%';
  }

  @override
  String recapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get recapRoutinesGreat =>
      'Incredible consistency! You\'re building routines that last — keep the chain going.';

  @override
  String get recapRoutinesGood =>
      'Solid month! You showed up more often than not. One more push and next month is your best yet.';

  @override
  String get recapRoutinesStarting =>
      'Every check-in counts. Pick one routine to focus on and watch it grow.';

  @override
  String get recapRoutinesEmpty =>
      'No routines yet. Start one tiny habit next month — two minutes a day is enough.';

  @override
  String get recapTasksTitle => 'Tasks';

  @override
  String get recapTasksHeroLabel => 'tasks completed';

  @override
  String get recapStatAdded => 'Added';

  @override
  String get recapStatStillOpen => 'Still open';

  @override
  String get recapTasksGreat =>
      'You crushed your to-do list! That momentum is yours to keep.';

  @override
  String get recapTasksGood =>
      'Great progress — you got most things done. Keep that rhythm going.';

  @override
  String get recapTasksStarting =>
      'Some tasks slipped, and that\'s okay. Start next month with just one thing a day.';

  @override
  String get recapTasksEmpty =>
      'A fresh list awaits. Jot down one thing you want to get done next month.';

  @override
  String get recapMoneyTitle => 'Cashflow';

  @override
  String get recapMoneyHeroLabel => 'spent';

  @override
  String get recapStatIncome => 'Income';

  @override
  String get recapStatNet => 'Net';

  @override
  String get recapStatNoSpendDays => 'No-spend days';

  @override
  String get recapStatTopCategory => 'Top spending';

  @override
  String get recapStatBudgetUsed => 'Budget used';

  @override
  String get recapMoneyGreat =>
      'Nicely done — you kept your spending in check. Future you says thanks!';

  @override
  String get recapMoneyGood =>
      'You earned more than you spent. Keep tracking and the savings will follow.';

  @override
  String get recapMoneyStarting =>
      'Spending ran ahead this month. Noticing is the first step — and you\'re already tracking it.';

  @override
  String get recapMoneyEmpty =>
      'Nothing logged yet. Try tracking every spend next month — it\'s eye-opening.';

  @override
  String get recapAiTitle => 'AI Lab';

  @override
  String get recapAiHeroLabel => 'food scans';

  @override
  String get recapStatAvgCalories => 'Avg. per scan';

  @override
  String get recapStatTotalCalories => 'Total';

  @override
  String get recapStatTopFood => 'Most scanned';

  @override
  String recapKcal(int count) {
    return '$count kcal';
  }

  @override
  String get recapAiGreat =>
      'You\'re a mindful eater! Knowing what\'s on your plate is a superpower.';

  @override
  String get recapAiGood =>
      'Nice curiosity! Keep scanning to learn more about what fuels you.';

  @override
  String get recapAiStarting =>
      'A great start. Try scanning a meal a day to spot your patterns.';

  @override
  String get recapAiEmpty =>
      'Haven\'t tried the AI Lab yet? Snap your next meal and see what\'s inside.';

  @override
  String get recapAiUnavailable =>
      'Couldn\'t load your AI scans — check your connection and open the recap again.';

  @override
  String get recapOutroTitle => 'Keep going!';

  @override
  String get recapOutroLabel => 'you\'ve got this';

  @override
  String recapOutroBody(String month) {
    return 'Small steps every day add up to big changes. Here\'s to an even better $month.';
  }

  @override
  String get recapOutroSoFarBody =>
      'There\'s still time left this month — finish strong, one small step at a time.';

  @override
  String get settingsRecapRevisit => 'Revisit a monthly recap';

  @override
  String get settingsRecapRevisitSubtitle => 'Replay any of the last 12 months';

  @override
  String get settingsRecapPickerTitle => 'Pick a month';

  @override
  String settingsRecapSoFar(String month) {
    return '$month (so far)';
  }

  @override
  String get settingsGlassStyleTitle => 'Glass style';

  @override
  String get settingsGlassStyleLiquid => 'Liquid glass';

  @override
  String get settingsGlassStyleLiquidBody =>
      'Refracting glass with fluid, springy animations';

  @override
  String get settingsGlassStyleFrosted => 'Frosted glass';

  @override
  String get settingsGlassStyleFrostedBody =>
      'The classic blurred look, lighter on older phones';

  @override
  String get settingsBackgroundTitle => 'Background';

  @override
  String get settingsBackgroundDefault => 'Default';

  @override
  String get settingsBackgroundCustom => 'Custom photo';

  @override
  String get settingsBackgroundChoose => 'Choose from gallery';

  @override
  String get settingsBackgroundReset => 'Reset to default';

  @override
  String get settingsBackgroundUpdated => 'Background updated';

  @override
  String settingsBackgroundError(String error) {
    return 'Couldn\'t change the background: $error';
  }

  @override
  String get exerciseHistory => 'History';

  @override
  String exerciseShowAll(int count) {
    return 'Show all ($count more)';
  }

  @override
  String get exerciseShowLess => 'Show less';

  @override
  String get exerciseBreathingSection => 'Breathing exercise';

  @override
  String get exerciseActivitySection => 'Activity';

  @override
  String get breathingEqualName => 'Equal Breathing';

  @override
  String get breathingEqualDescription =>
      'Inhale and release for the same count to steady your mind.';

  @override
  String get breathingBoxName => 'Box Breathing';

  @override
  String get breathingBoxDescription =>
      'Four equal sides — inhale, hold, release, hold. Great for focus.';

  @override
  String get breathing478Name => '4-7-8 Breathing';

  @override
  String get breathing478Description =>
      'A long hold and a slow release to help you unwind or fall asleep.';

  @override
  String get breathingHoldTestName => 'Breath Holding Test';

  @override
  String get breathingHoldTestDescription =>
      'Breathe in, then hold for as long as you comfortably can. Tap Release when you\'re done.';

  @override
  String get breathingCustomName => 'Customize';

  @override
  String get breathingCustomDescription => 'Set your own count for each step.';

  @override
  String breathingPatternStep(String phase, int seconds) {
    return '$phase ${seconds}s';
  }

  @override
  String breathingPatternStepOpen(String phase) {
    return '$phase as long as you can';
  }

  @override
  String get breathingPhaseInhale => 'Inhale';

  @override
  String get breathingPhaseHold => 'Hold';

  @override
  String get breathingPhaseExhale => 'Release';

  @override
  String get breathingPhaseRest => 'Breathe normally';

  @override
  String get breathingStart => 'Start';

  @override
  String get breathingPause => 'Pause';

  @override
  String get breathingResume => 'Resume';

  @override
  String get breathingFinish => 'Finish';

  @override
  String get breathingReleaseButton => 'Release';

  @override
  String get breathingReady => 'Tap to start';

  @override
  String get breathingPaused => 'Paused';

  @override
  String get breathingElapsed => 'Time elapsed';

  @override
  String get breathingCycles => 'Cycles';

  @override
  String get breathingBestHold => 'Best hold';

  @override
  String breathingSessionSaved(String duration, int cycles) {
    String _temp0 = intl.Intl.pluralLogic(
      cycles,
      locale: localeName,
      other: '$cycles cycles',
      one: '1 cycle',
    );
    return 'Session saved · $duration · $_temp0';
  }

  @override
  String get breathingSessionTooShort =>
      'Too short to save — sessions under 10 seconds aren\'t counted.';

  @override
  String breathingSaveError(String error) {
    return 'Couldn\'t save the session: $error';
  }

  @override
  String get breathingSoundTooltip => 'Sound settings';

  @override
  String get breathingBackTooltip => 'Back';

  @override
  String get soundSettingsTitle => 'Sound';

  @override
  String get soundVoiceGuide => 'Voice guide';

  @override
  String get soundVoiceGuideSubtitle =>
      'Says each step out loud: inhale, hold, release';

  @override
  String get soundVoiceVolume => 'Voice volume';

  @override
  String get soundAmbience => 'Ambience';

  @override
  String get soundAmbienceVolume => 'Ambience volume';

  @override
  String get ambienceNone => 'Off';

  @override
  String get ambienceRain => 'Rain';

  @override
  String get ambienceOcean => 'Ocean';

  @override
  String get ambienceWind => 'Wind';

  @override
  String get ambienceDrone => 'Calm drone';

  @override
  String get customPatternTitle => 'Customize breathing';

  @override
  String get customPatternHoldAfter => 'Hold after release';

  @override
  String get customPatternSave => 'Save pattern';

  @override
  String get customPatternEdit => 'Edit pattern';

  @override
  String customPatternSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String customPatternCycle(int seconds) {
    return 'One cycle: ${seconds}s';
  }

  @override
  String customPatternDecrease(String step) {
    return 'Decrease $step';
  }

  @override
  String customPatternIncrease(String step) {
    return 'Increase $step';
  }

  @override
  String get exerciseStatSessions => 'Sessions';

  @override
  String get exerciseStatTimeSpent => 'Time spent';

  @override
  String get exerciseStatStreak => 'Day streak';

  @override
  String exerciseDurationHours(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String exerciseDurationMinutes(int minutes) {
    return '${minutes}m';
  }

  @override
  String exerciseDurationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String exerciseCalendarDay(String date, int sessions, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return '$date: $_temp0 · $duration';
  }

  @override
  String exerciseCalendarDayEmpty(String date) {
    return '$date: no sessions';
  }

  @override
  String exerciseCalendarMonth(int sessions, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return 'This month: $_temp0 · $duration';
  }

  @override
  String get exerciseCalendarPrevious => 'Previous month';

  @override
  String get exerciseCalendarNext => 'Next month';

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodNeutral => 'Neutral';

  @override
  String get moodSad => 'Sad';

  @override
  String get moodAnxious => 'Anxious';

  @override
  String get moodExcited => 'Excited';

  @override
  String get journalTypeReview => 'Today review';

  @override
  String get journalTypePlan => 'Plan';

  @override
  String get journalTypeGratitude => 'Gratitude';

  @override
  String get journalTypeReviewHint => 'How did today go?';

  @override
  String get journalTypePlanHint => 'What do you want to get done today?';

  @override
  String get journalTypeGratitudeHint => 'What are you grateful for today?';

  @override
  String get mindfulnessTabTitle => 'Mindfulness';

  @override
  String get journalTodaySection => 'Today\'s journal';

  @override
  String get journalWrite => 'Write';

  @override
  String get journalHistoryTitle => 'Journal history';

  @override
  String get journalHistoryMonthEmpty => 'No entries this month';

  @override
  String journalHistoryDayEmpty(String date) {
    return '$date: no entries';
  }

  @override
  String get exerciseActivityTitle => 'Exercise activity';

  @override
  String get homeAddTodo => 'Add todo';

  @override
  String get homeAddRoutine => 'Add routine';

  @override
  String get homeSectionMindfulness => 'Mindfulness';

  @override
  String get homeMindfulBreathingTitle => 'Breathing exercise';

  @override
  String get homeMindfulBreathingSubtitle => 'Slow down with a guided breath.';

  @override
  String get homeMindfulBreathingAction => 'Breathe';

  @override
  String get breathingPickerTitle => 'Choose a breathing exercise';

  @override
  String get loginTagline => 'Your day, a little more mindful.';

  @override
  String get loginFeatureJournalTitle => 'Daily journal';

  @override
  String get loginFeatureJournalBody =>
      'Plan your morning, review your evening, and note what you\'re grateful for.';

  @override
  String get loginFeatureRoutinesTitle => 'Tasks & routines';

  @override
  String get loginFeatureRoutinesBody =>
      'Build routines that stick and tick off tasks, with reminders that keep you on track.';

  @override
  String get loginFeatureMoneyTitle => 'Mindful spending';

  @override
  String get loginFeatureMoneyBody =>
      'Record spending and income, and see how much of your budget is left.';

  @override
  String get loginFeatureBreathingTitle => 'Guided breathing';

  @override
  String get loginFeatureBreathingBody =>
      'Slow down with breathing exercises, a voice guide, and calming ambience.';

  @override
  String get loginFeatureAiTitle => 'AI food check';

  @override
  String get loginFeatureAiBody =>
      'Snap a photo of your meal for a quick nutrition estimate.';

  @override
  String get loginFeatureRecapTitle => 'Monthly recap';

  @override
  String get loginFeatureRecapBody =>
      'Look back on your month, story-style, and keep the streak going.';

  @override
  String get weatherSunny => 'Bright';

  @override
  String get weatherPartlyCloudy => 'Mixed';

  @override
  String get weatherCloudy => 'Flat';

  @override
  String get weatherFoggy => 'Tired';

  @override
  String get weatherRainy => 'Low';

  @override
  String get weatherStormy => 'Tense';

  @override
  String get weatherReplySunny => 'Soak it up.';

  @override
  String get weatherReplyPartlyCloudy => 'A bit of everything — that\'s okay.';

  @override
  String get weatherReplyCloudy => 'Flat days count too.';

  @override
  String get weatherReplyFoggy => 'Go easy. Rest is allowed.';

  @override
  String get weatherReplyRainy => 'Rain passes. Be gentle with yourself.';

  @override
  String get weatherReplyStormy => 'Storms pass. One breath at a time.';

  @override
  String get checkinTagSleep => 'Sleep';

  @override
  String get checkinTagWork => 'Work';

  @override
  String get checkinTagFamily => 'Family';

  @override
  String get checkinTagFriends => 'Friends';

  @override
  String get checkinTagHealth => 'Health';

  @override
  String get checkinTagFood => 'Food';

  @override
  String get checkinTagMoney => 'Money';

  @override
  String get checkinTagMeTime => 'Me time';

  @override
  String get checkInTitle => 'What\'s the weather inside?';

  @override
  String get checkInBehindIt => 'What\'s behind it?';

  @override
  String get checkInNoteHint => 'Anything else? (optional)';

  @override
  String get checkInSave => 'Check in';

  @override
  String get checkInTryPause => 'Try a 1-minute pause';

  @override
  String get checkInSaved => 'Checked in';

  @override
  String get checkInDeleteTitle => 'Delete this check-in?';

  @override
  String get checkInDeleteBody => 'This can\'t be undone.';

  @override
  String get checkInDeleteError =>
      'Couldn\'t delete. Check your connection and try again.';

  @override
  String get innerWeatherTitle => 'Inner weather';

  @override
  String get innerWeatherPrompt => 'How\'s the weather inside?';

  @override
  String get innerWeatherPromptSubtitle => 'A two-second check-in';

  @override
  String get innerWeatherToday => 'Today\'s forecast';

  @override
  String get innerWeatherWeek => 'This week';

  @override
  String get innerWeatherAgain => 'Check in again';

  @override
  String innerWeatherAt(String weather, String time) {
    return '$weather at $time';
  }

  @override
  String get innerWeatherNone => 'No check-in';

  @override
  String get homeMindfulPauseTitle => '1-minute pause';

  @override
  String get homeMindfulPauseSubtitle => 'Reset in a minute';

  @override
  String get homeMindfulPauseAction => 'Pause';

  @override
  String get writeCheckIn => 'Check in';

  @override
  String get intentionPickTitle => 'Pick a word for today';

  @override
  String intentionTodayPill(String word) {
    return 'Today\'s word · $word';
  }

  @override
  String intentionReflectPill(String word) {
    return 'Did you live \"$word\" today?';
  }

  @override
  String get intentionSurprise => 'Surprise me';

  @override
  String get intentionOwnHint => 'Or write your own';

  @override
  String get intentionSet => 'Set word';

  @override
  String get intentionReflectTitle => 'Did you live it?';

  @override
  String get intentionLived => 'Yes!';

  @override
  String get intentionPartly => 'A little';

  @override
  String get intentionNotToday => 'Not today';

  @override
  String get intentionReplyLived => 'Lovely. Keep it close tomorrow too.';

  @override
  String get intentionReplyPartly => 'A little counts.';

  @override
  String get intentionReplyNotToday => 'Tomorrow\'s a new word.';

  @override
  String get intentionChange => 'Change word';

  @override
  String get intentionSuggestions =>
      'Patient|Present|Kind|Brave|Gentle|Focused|Curious|Grateful|Calm|Playful|Honest|Steady';

  @override
  String get settingsMindfulBellTitle => 'Mindful bell';

  @override
  String get settingsMindfulBellOff => 'A gentle pause a few times a day';

  @override
  String settingsMindfulBellOn(int count) {
    return '$count× a day, between 9:00 and 20:00';
  }

  @override
  String settingsMindfulBellCount(int count) {
    return '$count× a day';
  }

  @override
  String get notifMindfulBellChannelName => 'Mindful bell';

  @override
  String get notifMindfulBellChannelDescription =>
      'Gentle pauses during the day';

  @override
  String get notifMindfulBellTitle => 'Mindful bell';

  @override
  String get bellPromptBreaths => 'Pause. Take three slow breaths.';

  @override
  String get bellPromptHear => 'What can you hear right now?';

  @override
  String get bellPromptShoulders => 'Unclench your jaw. Drop your shoulders.';

  @override
  String get bellPromptFeet => 'Feel your feet on the ground.';

  @override
  String get bellPromptBeauty => 'Look up. Find one thing that\'s beautiful.';

  @override
  String get pauseTitle => 'Take a pause';

  @override
  String get pauseSubtitle => 'One minute. Nothing to get right.';

  @override
  String get pauseBreathsTitle => 'Three breaths';

  @override
  String get pauseBreathsSubtitle => 'About 30 seconds';

  @override
  String get pauseGroundingTitle => '5-4-3-2-1';

  @override
  String get pauseStartAction => 'Start';

  @override
  String get pauseGroundingSubtitle => 'Come back to your senses';

  @override
  String get pauseBodyTitle => 'Body check';

  @override
  String get pauseBodySubtitle => 'Soften from head to toe';

  @override
  String get pauseBreatheIn => 'Breathe in';

  @override
  String get pauseBreatheOut => 'Breathe out';

  @override
  String get pauseTapToStart => 'Tap to start';

  @override
  String get pauseSenseSee => '5 things you can see';

  @override
  String get pauseSenseTouch => '4 things you can touch';

  @override
  String get pauseSenseHear => '3 things you can hear';

  @override
  String get pauseSenseSmell => '2 things you can smell';

  @override
  String get pauseSenseTaste => '1 thing you can taste';

  @override
  String get pauseGroundingTap => 'Tap for each one you notice';

  @override
  String get pauseBodyJaw => 'Soften your jaw';

  @override
  String get pauseBodyShoulders => 'Let your shoulders drop';

  @override
  String get pauseBodyHands => 'Unclench your hands';

  @override
  String get pauseBodyBelly => 'Let your belly be soft';

  @override
  String get pauseBodyFeet => 'Feel your feet, heavy and warm';

  @override
  String get pauseTapToSkip => 'Tap to move on';

  @override
  String get pauseDoneTitle => 'Welcome back.';

  @override
  String get pauseDoneWeather => 'How\'s the weather now?';

  @override
  String get pauseAgain => 'Another one';

  @override
  String get gratitudeMemoryTitle => 'A good memory';

  @override
  String get gratitudeMemoryYearAgo => 'A year ago today';

  @override
  String get gratitudeMemoryMonthAgo => 'A month ago today';

  @override
  String gratitudeMemoryFrom(String date) {
    return 'From $date';
  }

  @override
  String get habitFreshStart => 'Fresh start';

  @override
  String get habitRestDayHint => 'One rest day a week won\'t break a streak.';

  @override
  String get intentionPickTomorrowTitle => 'Pick a word for tomorrow';

  @override
  String get windDownTitle => 'Wind down';

  @override
  String get windDownSubtitle => 'Three small steps to close the day';

  @override
  String get windDownIntro => 'Let the day go, one step at a time.';

  @override
  String get windDownStart => 'Start';

  @override
  String get windDownStepReview => 'Review today';

  @override
  String get windDownStepReviewBody => 'A few lines on how it went';

  @override
  String get windDownStepBreathe => 'Breathe 4-7-8';

  @override
  String get windDownStepBreatheBody => 'Slows the body down for sleep';

  @override
  String get windDownStepWord => 'Tomorrow\'s word';

  @override
  String get windDownStepWordBody => 'Pick one to wake up to';

  @override
  String windDownStepWordSet(String word) {
    return 'Tomorrow: $word';
  }

  @override
  String get windDownDoneTitle => 'Sleep well.';

  @override
  String get windDownDoneBody => 'The day is done. You did enough.';

  @override
  String get aiHistoryTitle => 'AI history';

  @override
  String get aiHistoryNote =>
      'Every AI request on this device, retries included.';

  @override
  String get aiHistoryEmpty => 'Your AI requests will show here.';

  @override
  String get aiHistoryClear => 'Clear history';

  @override
  String get aiHistoryClearTitle => 'Clear AI history?';

  @override
  String get aiHistoryClearBody =>
      'Only this list is cleared — saved scans and advice stay.';

  @override
  String get aiHistoryFoodScan => 'Food scan';

  @override
  String get aiHistoryMoneyAdvice => 'Money advice';

  @override
  String get aiHistoryReflection => 'Weekly reflection';

  @override
  String get aiHistoryPrompts => 'Journal prompts';

  @override
  String get aiHistorySuccess => 'Done';

  @override
  String get aiHistoryNoResult => 'No result';

  @override
  String get aiHistoryFailed => 'Failed';

  @override
  String get aiHistoryTimeout => 'Timed out';

  @override
  String get aiHistoryOffline => 'Offline';

  @override
  String get aiHistoryBusy => 'AI busy';

  @override
  String get aiHistoryApiError => 'AI error';

  @override
  String aiHistoryKcal(String name, int kcal) {
    return '$name · $kcal kcal';
  }

  @override
  String aiHistorySeconds(String seconds) {
    return '${seconds}s';
  }

  @override
  String aiHistoryTokens(int prompt, int reply) {
    return '$prompt → $reply tokens';
  }

  @override
  String get recapWeatherHeroLabel => 'check-ins with yourself';

  @override
  String get recapStatMostCommonWeather => 'Most often';

  @override
  String get recapStatDaysCheckedIn => 'Days checked in';

  @override
  String get recapStatBrightDays => 'Bright days';

  @override
  String recapWeatherInsight(String routine) {
    return 'On days you did $routine, your inner weather was brighter.';
  }

  @override
  String get recapWeatherGreat =>
      'You checked in with yourself almost every day. That\'s the practice.';

  @override
  String get recapWeatherGood =>
      'You kept noticing how you feel. Keep it going.';

  @override
  String get recapWeatherStarting =>
      'A few check-ins already — every one counts.';

  @override
  String get recapWeatherEmpty =>
      'Try a two-second check-in: how\'s the weather inside?';

  @override
  String get moneyNeedHeading => 'Need or want? (optional)';

  @override
  String get moneyNeedNeed => 'Need';

  @override
  String get moneyNeedWant => 'Want';

  @override
  String get moneyNeedImpulse => 'Impulse';

  @override
  String get moneyFeelingHeading => 'How did you feel? (optional)';

  @override
  String get moneyMindfulTitle => 'Mindful spending';

  @override
  String moneyMindfulImpulseWeather(String weather) {
    return 'Impulse buys came most on $weather days.';
  }

  @override
  String get aiHungerHeading => 'How hungry were you? (optional)';

  @override
  String get aiHungerStarving => 'Starving';

  @override
  String get aiHungerHungry => 'Hungry';

  @override
  String get aiHungerPeckish => 'Peckish';

  @override
  String get aiHungerNotHungry => 'Not really';

  @override
  String get aiScanSavedNotHungry =>
      'Saved. Eating without hunger? A 1-minute pause can help next time.';

  @override
  String weeklyReflectionPrompt(String data) {
    return 'You are a warm, gentle journaling companion. Below is one week of someone\'s journal entries, mood check-ins (as inner weather), words of the day, routines and breathing.\n\n$data\n\nWrite a short, kind reflection on their week. Notice patterns and good moments. Never judge, diagnose or give medical advice, and never scold about missed routines or heavy weather — feelings are not good or bad. Speak to them as \"you\". Don\'t quote the data back word for word.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly these keys:\n\"summary\": a string of two or three sentences on how the week went,\n\"highlights\": an array of 2 to 3 short strings, each a good moment or pattern worth noticing,\n\"suggestion\": a string with one small, gentle thing to try next week,\n\"question\": a string with one open question to reflect on.';
  }

  @override
  String journalPromptsPrompt(String data) {
    return 'You suggest journal prompts. Here is what\'s known about the person right now:\n\n$data\n\nSuggest 3 short, open, kind journal prompts that fit the entry type and how they seem to feel — one sentence each, under 12 words. No advice, no judgment, no questions about health.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly one key:\n\"prompts\": an array of 3 strings.';
  }

  @override
  String get reflectWeekTitle => 'Reflect on my week';

  @override
  String get reflectWeekSubtitle =>
      'AI reads this week\'s journal and check-ins — only when you tap';

  @override
  String get reflectWeekAction => 'Reflect';

  @override
  String get reflectWeekLoading => 'Reflecting on your week…';

  @override
  String get reflectWeekInProgress => 'Still reflecting on your week…';

  @override
  String get reflectWeekEmpty =>
      'Write a journal entry or check in first — then there\'s a week to reflect on.';

  @override
  String get reflectWeekReady =>
      'Your week\'s reflection is ready — tap to view';

  @override
  String get reflectSheetTitle => 'Your week';

  @override
  String get reflectHighlights => 'Good moments';

  @override
  String get reflectSuggestion => 'Something gentle to try';

  @override
  String get reflectQuestion => 'A question to sit with';

  @override
  String get reflectDisclaimer =>
      'AI reflections can be off. Kept only in this device\'s AI history.';

  @override
  String get notifReflectionProgressTitle => 'Weekly reflection';

  @override
  String get notifReflectionFailedTitle => 'Couldn\'t reflect on your week';

  @override
  String get notifReflectionProgressChannelName => 'Weekly reflection progress';

  @override
  String get notifReflectionProgressChannelDescription =>
      'Shows while your weekly reflection is being written';

  @override
  String get notifReflectionResultChannelName => 'Weekly reflection results';

  @override
  String get notifReflectionResultChannelDescription =>
      'When a weekly reflection couldn\'t be written';

  @override
  String get journalSuggestPrompt => 'Suggest a prompt';

  @override
  String get journalSuggestingPrompts => 'Thinking of prompts…';

  @override
  String journalPromptsFailed(String message) {
    return 'Couldn\'t get prompts: $message';
  }

  @override
  String get aiFeaturesTitle => 'AI features';

  @override
  String get aiFeatureAdviceSubtitle =>
      'Where this month\'s money goes, and how to save';

  @override
  String get aiFeatureAdviceAction => 'Ask';

  @override
  String get aiFeaturePromptsSubtitle =>
      'Ideas to get you writing, in the journal sheet';

  @override
  String get aiFeaturePromptsAction => 'Write';

  @override
  String get aiFeatureScanSubtitle => 'Snap a meal for a nutrition estimate';

  @override
  String get aiFeatureScanAction => 'Scan';

  @override
  String get pauseVoiceMute => 'Mute voice';

  @override
  String get pauseVoiceUnmute => 'Turn voice on';
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonPageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page. Check your connection.'**
  String get commonPageLoadFailed;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonViewAll.
  ///
  /// In en, this message translates to:
  /// **'view all'**
  String get commonViewAll;

  /// No description provided for @commonRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get commonArchive;

  /// No description provided for @settingsLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageTitle;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageSystemWithCurrent.
  ///
  /// In en, this message translates to:
  /// **'System default ({language})'**
  String settingsLanguageSystemWithCurrent(String language);

  /// No description provided for @languageNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// No description provided for @languageNameBahasa.
  ///
  /// In en, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageNameBahasa;

  /// No description provided for @aiErrorNotFood.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t identify food. Try a clearer photo.'**
  String get aiErrorNotFood;

  /// No description provided for @aiErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet.'**
  String get aiErrorNoConnection;

  /// No description provided for @aiErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Try again.'**
  String get aiErrorTimeout;

  /// No description provided for @aiErrorCompressFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to compress image'**
  String get aiErrorCompressFailed;

  /// No description provided for @aiNotifAnalyzingBody.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your food…'**
  String get aiNotifAnalyzingBody;

  /// No description provided for @aiNotifRetryingBody.
  ///
  /// In en, this message translates to:
  /// **'Google\'s servers are busy — retrying (attempt {attempt}/{maxAttempts})…'**
  String aiNotifRetryingBody(int attempt, int maxAttempts);

  /// No description provided for @aiActivityRetrying.
  ///
  /// In en, this message translates to:
  /// **'{task} · attempt {attempt}/{maxAttempts}'**
  String aiActivityRetrying(String task, int attempt, int maxAttempts);

  /// No description provided for @aiActivityFoodReady.
  ///
  /// In en, this message translates to:
  /// **'Food result ready — tap to view'**
  String get aiActivityFoodReady;

  /// No description provided for @aiActivityAdviceReady.
  ///
  /// In en, this message translates to:
  /// **'Spending advice ready — tap to view'**
  String get aiActivityAdviceReady;

  /// No description provided for @aiScanInProgress.
  ///
  /// In en, this message translates to:
  /// **'Still analyzing your last photo — it\'s shown at the top of the screen.'**
  String get aiScanInProgress;

  /// No description provided for @aiScanSaved.
  ///
  /// In en, this message translates to:
  /// **'Scan saved!'**
  String get aiScanSaved;

  /// No description provided for @aiMainIngredients.
  ///
  /// In en, this message translates to:
  /// **'Main ingredients'**
  String get aiMainIngredients;

  /// No description provided for @aiResultDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI estimates may vary based on portion size, preparation method, and ingredients.'**
  String get aiResultDisclaimer;

  /// No description provided for @aiLowConfidenceWarning.
  ///
  /// In en, this message translates to:
  /// **'Low confidence — try a clearer, closer photo.'**
  String get aiLowConfidenceWarning;

  /// No description provided for @aiDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get aiDismiss;

  /// No description provided for @aiDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get aiDiscard;

  /// No description provided for @aiSaveScan.
  ///
  /// In en, this message translates to:
  /// **'Save scan'**
  String get aiSaveScan;

  /// No description provided for @aiMacroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get aiMacroProtein;

  /// No description provided for @aiMacroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get aiMacroCarbs;

  /// No description provided for @aiMacroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get aiMacroFat;

  /// No description provided for @aiMacroFiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get aiMacroFiber;

  /// No description provided for @aiConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'Confident'**
  String get aiConfidenceHigh;

  /// No description provided for @aiConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Uncertain'**
  String get aiConfidenceLow;

  /// No description provided for @aiConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Estimate'**
  String get aiConfidenceMedium;

  /// No description provided for @aiCaloriesUnit.
  ///
  /// In en, this message translates to:
  /// **'calories'**
  String get aiCaloriesUnit;

  /// No description provided for @aiPerServing.
  ///
  /// In en, this message translates to:
  /// **'per serving'**
  String get aiPerServing;

  /// No description provided for @aiAnalyzingTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your food...'**
  String get aiAnalyzingTitle;

  /// No description provided for @aiExperimentalTitle.
  ///
  /// In en, this message translates to:
  /// **'Experimental AI Features'**
  String get aiExperimentalTitle;

  /// No description provided for @aiExperimentalBody.
  ///
  /// In en, this message translates to:
  /// **'AI estimates may not be accurate. Use as a guide only — not medical advice.'**
  String get aiExperimentalBody;

  /// No description provided for @aiFoodCheckerTitle.
  ///
  /// In en, this message translates to:
  /// **'Food Calorie Checker'**
  String get aiFoodCheckerTitle;

  /// No description provided for @aiChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get aiChooseFromGallery;

  /// No description provided for @aiUnknownFood.
  ///
  /// In en, this message translates to:
  /// **'Unknown food'**
  String get aiUnknownFood;

  /// No description provided for @aiKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get aiKcal;

  /// No description provided for @aiRecentScans.
  ///
  /// In en, this message translates to:
  /// **'Recent scans'**
  String get aiRecentScans;

  /// No description provided for @aiNoScansYet.
  ///
  /// In en, this message translates to:
  /// **'No scans yet. Try scanning your next meal!'**
  String get aiNoScansYet;

  /// No description provided for @aiLoadScansFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load scans'**
  String get aiLoadScansFailed;

  /// No description provided for @geminiErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get geminiErrorUnknown;

  /// No description provided for @geminiErrorInvalidKey.
  ///
  /// In en, this message translates to:
  /// **'Invalid Gemini API key. Check GEMINI_API_KEY in .env.'**
  String get geminiErrorInvalidKey;

  /// No description provided for @geminiErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'Google\'s AI service is busy right now. Try again in a moment.'**
  String get geminiErrorBusy;

  /// No description provided for @geminiErrorQuota.
  ///
  /// In en, this message translates to:
  /// **'You\'ve hit the AI usage limit. Try again later.'**
  String get geminiErrorQuota;

  /// No description provided for @geminiErrorModelUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI model unavailable. The app may need updating.'**
  String get geminiErrorModelUnavailable;

  /// No description provided for @geminiErrorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'AI access denied. Check your API key\'s permissions.'**
  String get geminiErrorPermissionDenied;

  /// No description provided for @geminiErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'AI service error. Try again later.'**
  String get geminiErrorGeneric;

  /// No description provided for @notifBudgetResetTitle.
  ///
  /// In en, this message translates to:
  /// **'New month, new budget'**
  String get notifBudgetResetTitle;

  /// No description provided for @notifBudgetResetBody.
  ///
  /// In en, this message translates to:
  /// **'Your budget has reset.'**
  String get notifBudgetResetBody;

  /// No description provided for @notifBudgetChannelName.
  ///
  /// In en, this message translates to:
  /// **'Budget reminders'**
  String get notifBudgetChannelName;

  /// No description provided for @notifBudgetChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget reset reminder'**
  String get notifBudgetChannelDescription;

  /// No description provided for @notifTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get notifTestTitle;

  /// No description provided for @notifTestBody.
  ///
  /// In en, this message translates to:
  /// **'If you see this, notification delivery works on this device.'**
  String get notifTestBody;

  /// No description provided for @notifDebugChannelName.
  ///
  /// In en, this message translates to:
  /// **'Debug test notifications'**
  String get notifDebugChannelName;

  /// No description provided for @notifDebugChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A manually triggered test notification, from Settings'**
  String get notifDebugChannelDescription;

  /// No description provided for @notifJournalMorningTitle.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get notifJournalMorningTitle;

  /// No description provided for @notifJournalMorningBody.
  ///
  /// In en, this message translates to:
  /// **'Time to write in your journal'**
  String get notifJournalMorningBody;

  /// No description provided for @notifJournalEveningTitle.
  ///
  /// In en, this message translates to:
  /// **'How was your day?'**
  String get notifJournalEveningTitle;

  /// No description provided for @notifJournalEveningBody.
  ///
  /// In en, this message translates to:
  /// **'Write it down'**
  String get notifJournalEveningBody;

  /// No description provided for @notifJournalChannelName.
  ///
  /// In en, this message translates to:
  /// **'Journal reminders'**
  String get notifJournalChannelName;

  /// No description provided for @notifJournalChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Daily journaling reminders'**
  String get notifJournalChannelDescription;

  /// No description provided for @notifHabitBody.
  ///
  /// In en, this message translates to:
  /// **'Time for {habitName}'**
  String notifHabitBody(String habitName);

  /// No description provided for @notifHabitChannelName.
  ///
  /// In en, this message translates to:
  /// **'Habit reminders'**
  String get notifHabitChannelName;

  /// No description provided for @notifHabitChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders to complete your habits'**
  String get notifHabitChannelDescription;

  /// No description provided for @notifTaskChannelName.
  ///
  /// In en, this message translates to:
  /// **'Task reminders'**
  String get notifTaskChannelName;

  /// No description provided for @notifTaskChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders for tasks with a due date'**
  String get notifTaskChannelDescription;

  /// No description provided for @notifTaskMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get notifTaskMarkDone;

  /// No description provided for @notifFoodScanProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Analyzing your food…'**
  String get notifFoodScanProgressTitle;

  /// No description provided for @notifFoodScanProgressChannelName.
  ///
  /// In en, this message translates to:
  /// **'Food scan progress'**
  String get notifFoodScanProgressChannelName;

  /// No description provided for @notifFoodScanProgressChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows while a food photo is being analyzed'**
  String get notifFoodScanProgressChannelDescription;

  /// No description provided for @notifFoodScanFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Food scan failed'**
  String get notifFoodScanFailedTitle;

  /// No description provided for @notifFoodScanResultChannelName.
  ///
  /// In en, this message translates to:
  /// **'Food scan result'**
  String get notifFoodScanResultChannelName;

  /// No description provided for @notifFoodScanResultChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'A food scan that failed after retrying'**
  String get notifFoodScanResultChannelDescription;

  /// No description provided for @shortcutNewJournal.
  ///
  /// In en, this message translates to:
  /// **'New Journal'**
  String get shortcutNewJournal;

  /// No description provided for @shortcutNewTask.
  ///
  /// In en, this message translates to:
  /// **'New Task'**
  String get shortcutNewTask;

  /// No description provided for @shortcutNewHabit.
  ///
  /// In en, this message translates to:
  /// **'New Habit'**
  String get shortcutNewHabit;

  /// No description provided for @shortcutAddMoney.
  ///
  /// In en, this message translates to:
  /// **'Add Money'**
  String get shortcutAddMoney;

  /// No description provided for @shortcutScanFood.
  ///
  /// In en, this message translates to:
  /// **'Scan Food'**
  String get shortcutScanFood;

  /// No description provided for @widgetLabelTasks.
  ///
  /// In en, this message translates to:
  /// **'Todo'**
  String get widgetLabelTasks;

  /// No description provided for @widgetLabelHabits.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get widgetLabelHabits;

  /// No description provided for @widgetLabelShowMe.
  ///
  /// In en, this message translates to:
  /// **'Show me:'**
  String get widgetLabelShowMe;

  /// No description provided for @widgetChooseTasks.
  ///
  /// In en, this message translates to:
  /// **'Todo'**
  String get widgetChooseTasks;

  /// No description provided for @widgetChooseHabits.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get widgetChooseHabits;

  /// No description provided for @widgetTodaySpending.
  ///
  /// In en, this message translates to:
  /// **'Today\'s spending'**
  String get widgetTodaySpending;

  /// No description provided for @widgetRoutineDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get widgetRoutineDone;

  /// No description provided for @widgetRoutinesAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get widgetRoutinesAllDone;

  /// No description provided for @widgetNoRoutines.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get widgetNoRoutines;

  /// No description provided for @widgetDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String widgetDoneCount(int done, int total);

  /// No description provided for @widgetRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String widgetRemaining(int count);

  /// No description provided for @habitWeekdayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get habitWeekdayMon;

  /// No description provided for @habitWeekdayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get habitWeekdayTue;

  /// No description provided for @habitWeekdayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get habitWeekdayWed;

  /// No description provided for @habitWeekdayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get habitWeekdayThu;

  /// No description provided for @habitWeekdayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get habitWeekdayFri;

  /// No description provided for @habitWeekdaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get habitWeekdaySat;

  /// No description provided for @habitWeekdaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get habitWeekdaySun;

  /// No description provided for @habitRepeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get habitRepeatOn;

  /// No description provided for @habitCurrentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get habitCurrentStreak;

  /// No description provided for @habitLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get habitLongestStreak;

  /// No description provided for @habitSavedLocallySyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Saved locally — sync failed: {error}'**
  String habitSavedLocallySyncFailed(String error);

  /// No description provided for @habitEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitEditTitle;

  /// No description provided for @habitBuildNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Build new habit'**
  String get habitBuildNewTitle;

  /// No description provided for @habitSectionIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get habitSectionIcon;

  /// No description provided for @habitSectionColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get habitSectionColor;

  /// No description provided for @habitSectionReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get habitSectionReminder;

  /// No description provided for @habitSectionCustomActions.
  ///
  /// In en, this message translates to:
  /// **'Custom actions'**
  String get habitSectionCustomActions;

  /// No description provided for @habitCustomActionsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — e.g. Gym, Run, Walk'**
  String get habitCustomActionsHint;

  /// No description provided for @habitCustomActionsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for a single Done button'**
  String get habitCustomActionsEmptyHint;

  /// No description provided for @habitSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get habitSaveChanges;

  /// No description provided for @habitAddHabit.
  ///
  /// In en, this message translates to:
  /// **'Add habit'**
  String get habitAddHabit;

  /// No description provided for @habitFallbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Habit'**
  String get habitFallbackTitle;

  /// No description provided for @habitLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load habit: {error}'**
  String habitLoadError(String error);

  /// No description provided for @habitNameHint.
  ///
  /// In en, this message translates to:
  /// **'Habit name...'**
  String get habitNameHint;

  /// No description provided for @habitIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Routines repeat every day'**
  String get habitIntroTitle;

  /// No description provided for @habitIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Pick a small habit — a walk, water, reading — and check it off daily. Mindful tracks your streak and can remind you on the days you choose.'**
  String get habitIntroBody;

  /// No description provided for @habitIntroAction.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get habitIntroAction;

  /// No description provided for @habitSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync \"{name}\": {error}'**
  String habitSyncFailed(String name, String error);

  /// No description provided for @habitArchiveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive habit?'**
  String get habitArchiveConfirmTitle;

  /// No description provided for @habitArchiveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be hidden from today\'s list. Find it under Archived in Routines.'**
  String habitArchiveConfirmBody(String name);

  /// No description provided for @habitDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete habit?'**
  String get habitDeleteConfirmTitle;

  /// No description provided for @habitDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and its history will be removed.'**
  String habitDeleteConfirmBody(String name);

  /// No description provided for @habitTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get habitTabTitle;

  /// No description provided for @habitLoadListError.
  ///
  /// In en, this message translates to:
  /// **'Could not load habits: {error}'**
  String habitLoadListError(String error);

  /// No description provided for @habitAddAction.
  ///
  /// In en, this message translates to:
  /// **'+ Add action'**
  String get habitAddAction;

  /// No description provided for @planTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks & Routines'**
  String get planTabTitle;

  /// No description provided for @taskConvertToRoutine.
  ///
  /// In en, this message translates to:
  /// **'Convert to routine'**
  String get taskConvertToRoutine;

  /// No description provided for @habitConvertTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert to routine'**
  String get habitConvertTitle;

  /// No description provided for @habitConvertHint.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your tasks once this routine is saved.'**
  String habitConvertHint(String name);

  /// No description provided for @habitConvertSave.
  ///
  /// In en, this message translates to:
  /// **'Save routine'**
  String get habitConvertSave;

  /// No description provided for @habitArchivedLink.
  ///
  /// In en, this message translates to:
  /// **'Archived ({count})'**
  String habitArchivedLink(int count);

  /// No description provided for @habitArchivedTitle.
  ///
  /// In en, this message translates to:
  /// **'Archived routines'**
  String get habitArchivedTitle;

  /// No description provided for @habitArchivedHint.
  ///
  /// In en, this message translates to:
  /// **'Hidden from today\'s list, history kept. Restore one to track it again.'**
  String get habitArchivedHint;

  /// No description provided for @habitArchivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived routines'**
  String get habitArchivedEmpty;

  /// No description provided for @habitRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get habitRestore;

  /// No description provided for @habitActionSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Actions this month'**
  String get habitActionSummaryTitle;

  /// No description provided for @habitActionSummaryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 time} other{{count} times}}'**
  String habitActionSummaryCount(int count);

  /// No description provided for @habitDayLoggedAs.
  ///
  /// In en, this message translates to:
  /// **'Logged as'**
  String get habitDayLoggedAs;

  /// No description provided for @habitDayChangeTo.
  ///
  /// In en, this message translates to:
  /// **'Change to'**
  String get habitDayChangeTo;

  /// No description provided for @habitDayNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get habitDayNotDone;

  /// No description provided for @habitActionRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed action'**
  String get habitActionRemoved;

  /// No description provided for @habitSectionTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get habitSectionTags;

  /// No description provided for @habitTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional — e.g. Heavy, Easy. Add them to any day from the routine\'s calendar.'**
  String get habitTagsHint;

  /// No description provided for @habitAddTag.
  ///
  /// In en, this message translates to:
  /// **'+ Add tag'**
  String get habitAddTag;

  /// No description provided for @habitDayTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get habitDayTags;

  /// No description provided for @habitTagSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags this month'**
  String get habitTagSummaryTitle;

  /// No description provided for @habitTagTimes.
  ///
  /// In en, this message translates to:
  /// **'{label} ×{count}'**
  String habitTagTimes(String label, int count);

  /// No description provided for @habitTagCount.
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String habitTagCount(int count);

  /// No description provided for @habitTagDecrease.
  ///
  /// In en, this message translates to:
  /// **'Less {label}'**
  String habitTagDecrease(String label);

  /// No description provided for @habitTagIncrease.
  ///
  /// In en, this message translates to:
  /// **'More {label}'**
  String habitTagIncrease(String label);

  /// No description provided for @taskGroupUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get taskGroupUpcoming;

  /// No description provided for @taskGroupNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get taskGroupNoDate;

  /// No description provided for @taskIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear your head, one task at a time'**
  String get taskIntroTitle;

  /// No description provided for @taskIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Jot down what needs doing, give it a due date or a reminder, and break bigger jobs into subtasks. Today\'s tasks also show on your home screen.'**
  String get taskIntroBody;

  /// No description provided for @taskIntroAction.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskIntroAction;

  /// No description provided for @taskAllDone.
  ///
  /// In en, this message translates to:
  /// **'All caught up. Anything else on your mind?'**
  String get taskAllDone;

  /// No description provided for @taskCompletedSection.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String taskCompletedSection(int count);

  /// No description provided for @taskSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync \"{name}\": {error}'**
  String taskSyncFailed(String name, String error);

  /// No description provided for @taskTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Todo'**
  String get taskTabTitle;

  /// No description provided for @taskAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get taskAddTask;

  /// No description provided for @taskLoadListError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks: {error}'**
  String taskLoadListError(String error);

  /// No description provided for @taskAdded.
  ///
  /// In en, this message translates to:
  /// **'Task added'**
  String get taskAdded;

  /// No description provided for @taskUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taskUndo;

  /// No description provided for @taskSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get taskSheetTitle;

  /// No description provided for @taskAddDueDate.
  ///
  /// In en, this message translates to:
  /// **'Add due date'**
  String get taskAddDueDate;

  /// No description provided for @taskAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get taskAddReminder;

  /// No description provided for @taskSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get taskSaveChanges;

  /// No description provided for @taskNameHint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done?'**
  String get taskNameHint;

  /// No description provided for @taskAddSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Add subtasks'**
  String get taskAddSubtasks;

  /// No description provided for @taskAddSubtask.
  ///
  /// In en, this message translates to:
  /// **'+ Add subtask'**
  String get taskAddSubtask;

  /// No description provided for @taskSubtaskHint.
  ///
  /// In en, this message translates to:
  /// **'Subtask...'**
  String get taskSubtaskHint;

  /// No description provided for @taskSubtasks.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get taskSubtasks;

  /// No description provided for @taskLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load task: {error}'**
  String taskLoadError(String error);

  /// No description provided for @taskNotFound.
  ///
  /// In en, this message translates to:
  /// **'Task not found'**
  String get taskNotFound;

  /// No description provided for @detailSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a task or routine to see its details here'**
  String get detailSelectHint;

  /// No description provided for @taskMarkAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get taskMarkAsDone;

  /// No description provided for @taskDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskDeleteConfirmTitle;

  /// No description provided for @taskDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed.'**
  String taskDeleteConfirmBody(String name);

  /// No description provided for @homeSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get homeSettingsTooltip;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingMorningName.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String homeGreetingMorningName(String name);

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingAfternoonName.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String homeGreetingAfternoonName(String name);

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeGreetingEveningName.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String homeGreetingEveningName(String name);

  /// No description provided for @homeSectionTodayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Todo'**
  String get homeSectionTodayTasks;

  /// No description provided for @homeJournalPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Write today\'s plan'**
  String get homeJournalPlanTitle;

  /// No description provided for @homeJournalPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Outline your goals for a focused day.'**
  String get homeJournalPlanSubtitle;

  /// No description provided for @homeJournalPlanAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get homeJournalPlanAction;

  /// No description provided for @homeJournalReflectTitle.
  ///
  /// In en, this message translates to:
  /// **'Review today'**
  String get homeJournalReflectTitle;

  /// No description provided for @homeJournalReflectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reflect on your day\'s accomplishments.'**
  String get homeJournalReflectSubtitle;

  /// No description provided for @homeJournalReflectAction.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get homeJournalReflectAction;

  /// No description provided for @homeJournalGratitudeTitle.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal'**
  String get homeJournalGratitudeTitle;

  /// No description provided for @homeJournalGratitudeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Note something you\'re thankful for today.'**
  String get homeJournalGratitudeSubtitle;

  /// No description provided for @homeJournalGratitudeAction.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get homeJournalGratitudeAction;

  /// No description provided for @homeTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done today?'**
  String get homeTasksEmpty;

  /// No description provided for @homeSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sync \"{name}\": {error}'**
  String homeSyncFailed(String name, String error);

  /// No description provided for @homeHabitsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done!'**
  String get homeHabitsAllDone;

  /// No description provided for @homeBeMindfulIntro.
  ///
  /// In en, this message translates to:
  /// **'Mindful helps you slow down and live with intention — routines, tasks, money, food, breathing and journaling, all in one calm place. Try them one by one:'**
  String get homeBeMindfulIntro;

  /// No description provided for @homeBuildFirstRoutine.
  ///
  /// In en, this message translates to:
  /// **'Build your first routine'**
  String get homeBuildFirstRoutine;

  /// No description provided for @homeBuildFirstRoutineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Small daily habits add up over time.'**
  String get homeBuildFirstRoutineSubtitle;

  /// No description provided for @homeBuildFirstRoutineAction.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get homeBuildFirstRoutineAction;

  /// No description provided for @homeMindfulSpendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful with spending'**
  String get homeMindfulSpendingTitle;

  /// No description provided for @homeMindfulSpendingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record your spending to see where your money goes.'**
  String get homeMindfulSpendingSubtitle;

  /// No description provided for @homeMindfulSpendingAction.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get homeMindfulSpendingAction;

  /// No description provided for @homeMindfulTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful with your time'**
  String get homeMindfulTaskTitle;

  /// No description provided for @homeMindfulTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a task so nothing slips through today.'**
  String get homeMindfulTaskSubtitle;

  /// No description provided for @homeMindfulTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeMindfulTaskAction;

  /// No description provided for @homeMindfulFoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful with the food you eat'**
  String get homeMindfulFoodTitle;

  /// No description provided for @homeMindfulFoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap a meal and let AI estimate its nutrition.'**
  String get homeMindfulFoodSubtitle;

  /// No description provided for @homeMindfulFoodAction.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get homeMindfulFoodAction;

  /// No description provided for @homeMindfulBreathingStepTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful breathing'**
  String get homeMindfulBreathingStepTitle;

  /// No description provided for @homeMindfulBreathingStepSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a minute for a guided breath.'**
  String get homeMindfulBreathingStepSubtitle;

  /// No description provided for @homeMindfulBreathingStepAction.
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get homeMindfulBreathingStepAction;

  /// No description provided for @homeMindfulJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful with your thoughts'**
  String get homeMindfulJournalTitle;

  /// No description provided for @homeMindfulJournalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write your first journal entry.'**
  String get homeMindfulJournalSubtitle;

  /// No description provided for @homeMindfulJournalAction.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get homeMindfulJournalAction;

  /// No description provided for @homeMindfulBudgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful with your budget'**
  String get homeMindfulBudgetTitle;

  /// No description provided for @homeMindfulBudgetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a budget and see what\'s left each day.'**
  String get homeMindfulBudgetSubtitle;

  /// No description provided for @homeMindfulBudgetAction.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get homeMindfulBudgetAction;

  /// No description provided for @homeUnsyncedBanner.
  ///
  /// In en, this message translates to:
  /// **'Some changes haven\'t synced yet'**
  String get homeUnsyncedBanner;

  /// No description provided for @authSignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get authSignInWithGoogle;

  /// No description provided for @authSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed: {error}'**
  String authSignInFailed(String error);

  /// No description provided for @journalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search entries'**
  String get journalSearchHint;

  /// No description provided for @journalEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet'**
  String get journalEmpty;

  /// No description provided for @journalPhotoCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get journalPhotoCamera;

  /// No description provided for @journalPhotoGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get journalPhotoGallery;

  /// No description provided for @journalTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title...'**
  String get journalTitleHint;

  /// No description provided for @journalDeleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get journalDeleteEntry;

  /// No description provided for @journalAddSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s going on'**
  String get journalAddSheetTitle;

  /// No description provided for @journalSaveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get journalSaveEntry;

  /// No description provided for @journalDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry?'**
  String get journalDeleteConfirmTitle;

  /// No description provided for @journalDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the entry and its photos from Supabase.'**
  String get journalDeleteConfirmBody;

  /// No description provided for @moneyAddEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get moneyAddEntryTitle;

  /// No description provided for @moneyEditEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get moneyEditEntryTitle;

  /// No description provided for @moneyCategoryHeading.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get moneyCategoryHeading;

  /// No description provided for @moneySpendingTypeHeading.
  ///
  /// In en, this message translates to:
  /// **'Spending type'**
  String get moneySpendingTypeHeading;

  /// No description provided for @moneySpendingTypeEveryday.
  ///
  /// In en, this message translates to:
  /// **'Everyday'**
  String get moneySpendingTypeEveryday;

  /// No description provided for @moneySpendingTypeWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly bill'**
  String get moneySpendingTypeWeekly;

  /// No description provided for @moneySpendingTypeMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly bill'**
  String get moneySpendingTypeMonthly;

  /// No description provided for @moneySpendingTypeYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly bill'**
  String get moneySpendingTypeYearly;

  /// No description provided for @moneySpendingTypeEverydayHint.
  ///
  /// In en, this message translates to:
  /// **'Counts toward every budget.'**
  String get moneySpendingTypeEverydayHint;

  /// No description provided for @moneySpendingTypeWeeklyHint.
  ///
  /// In en, this message translates to:
  /// **'Skips your daily budget. Counts toward weekly, monthly and yearly.'**
  String get moneySpendingTypeWeeklyHint;

  /// No description provided for @moneySpendingTypeMonthlyHint.
  ///
  /// In en, this message translates to:
  /// **'Skips your daily and weekly budgets. Counts toward monthly and yearly.'**
  String get moneySpendingTypeMonthlyHint;

  /// No description provided for @moneySpendingTypeYearlyHint.
  ///
  /// In en, this message translates to:
  /// **'Only counts toward your yearly budget.'**
  String get moneySpendingTypeYearlyHint;

  /// No description provided for @moneyNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note...'**
  String get moneyNoteHint;

  /// No description provided for @moneySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get moneySaveChanges;

  /// No description provided for @moneyTypeToggleSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get moneyTypeToggleSpending;

  /// No description provided for @moneyTypeToggleIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get moneyTypeToggleIncome;

  /// No description provided for @moneyKeypadBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get moneyKeypadBackspace;

  /// No description provided for @moneyKeypadNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get moneyKeypadNext;

  /// No description provided for @moneyDateChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get moneyDateChange;

  /// No description provided for @moneyTypeSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get moneyTypeSpending;

  /// No description provided for @moneyTypeIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get moneyTypeIncome;

  /// No description provided for @moneyBudgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get moneyBudgetMonthly;

  /// No description provided for @moneyBudgetDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get moneyBudgetDaily;

  /// No description provided for @moneyBudgetWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get moneyBudgetWeekly;

  /// No description provided for @moneyBudgetYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get moneyBudgetYearly;

  /// No description provided for @moneyBudgetSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Budget settings'**
  String get moneyBudgetSettingsTitle;

  /// No description provided for @moneyMonthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get moneyMonthlyBudget;

  /// No description provided for @moneyDailyBudget.
  ///
  /// In en, this message translates to:
  /// **'Daily budget'**
  String get moneyDailyBudget;

  /// No description provided for @moneyWeeklyBudget.
  ///
  /// In en, this message translates to:
  /// **'Weekly budget'**
  String get moneyWeeklyBudget;

  /// No description provided for @moneyYearlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Yearly budget'**
  String get moneyYearlyBudget;

  /// No description provided for @moneySaveMonthly.
  ///
  /// In en, this message translates to:
  /// **'Save monthly'**
  String get moneySaveMonthly;

  /// No description provided for @moneySaveDaily.
  ///
  /// In en, this message translates to:
  /// **'Save daily'**
  String get moneySaveDaily;

  /// No description provided for @moneySaveWeekly.
  ///
  /// In en, this message translates to:
  /// **'Save weekly'**
  String get moneySaveWeekly;

  /// No description provided for @moneySaveYearly.
  ///
  /// In en, this message translates to:
  /// **'Save yearly'**
  String get moneySaveYearly;

  /// No description provided for @moneyDeleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get moneyDeleteEntryTitle;

  /// No description provided for @moneyDeleteEntryBody.
  ///
  /// In en, this message translates to:
  /// **'\"{category}\" will be removed.'**
  String moneyDeleteEntryBody(String category);

  /// No description provided for @moneyTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get moneyTabTitle;

  /// No description provided for @moneyBudgetIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get moneyBudgetIntroTitle;

  /// No description provided for @moneyBudgetIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Choose a daily, weekly, monthly or yearly amount. Mindful shows what\'s left as you spend, so you know where you stand before the period runs out.'**
  String get moneyBudgetIntroBody;

  /// No description provided for @moneySetBudget.
  ///
  /// In en, this message translates to:
  /// **'Set budget'**
  String get moneySetBudget;

  /// No description provided for @moneyBudgetShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show {count} more'**
  String moneyBudgetShowMore(int count);

  /// No description provided for @moneyBudgetShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get moneyBudgetShowLess;

  /// No description provided for @moneyBudgetHeading.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get moneyBudgetHeading;

  /// No description provided for @moneyBudgetSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Budget settings'**
  String get moneyBudgetSettingsTooltip;

  /// No description provided for @moneyBudgetOf.
  ///
  /// In en, this message translates to:
  /// **'of {currency} {amount}'**
  String moneyBudgetOf(String currency, String amount);

  /// No description provided for @moneyBudgetUntouched.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent yet'**
  String get moneyBudgetUntouched;

  /// No description provided for @moneyGaugeOver.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get moneyGaugeOver;

  /// No description provided for @moneyAmountLeft.
  ///
  /// In en, this message translates to:
  /// **'{currency} {amount} left'**
  String moneyAmountLeft(String currency, String amount);

  /// No description provided for @moneyPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get moneyPeriodThisWeek;

  /// No description provided for @moneyPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get moneyPeriodThisMonth;

  /// No description provided for @moneyPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get moneyPeriodAll;

  /// No description provided for @moneyNoEntriesInPeriod.
  ///
  /// In en, this message translates to:
  /// **'No entries in this period'**
  String get moneyNoEntriesInPeriod;

  /// No description provided for @moneySpendingIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Record your spending'**
  String get moneySpendingIntroTitle;

  /// No description provided for @moneySpendingIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Log what you spend and earn in a few taps. Mindful groups it by day and category, so you can see where your money really goes.'**
  String get moneySpendingIntroBody;

  /// No description provided for @moneySpendingIntroAction.
  ///
  /// In en, this message translates to:
  /// **'Record spending'**
  String get moneySpendingIntroAction;

  /// No description provided for @moneyRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Recap'**
  String get moneyRecapTitle;

  /// No description provided for @moneyRecapNoSpending.
  ///
  /// In en, this message translates to:
  /// **'No spending this month'**
  String get moneyRecapNoSpending;

  /// No description provided for @moneyRecapHistory.
  ///
  /// In en, this message translates to:
  /// **'Previous months'**
  String get moneyRecapHistory;

  /// No description provided for @moneyRecapHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashflow history'**
  String get moneyRecapHistoryTitle;

  /// No description provided for @moneyRecapDayHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to see what you spent'**
  String get moneyRecapDayHint;

  /// No description provided for @moneyRecapDaySpent.
  ///
  /// In en, this message translates to:
  /// **'{date}: spent {amount}'**
  String moneyRecapDaySpent(String date, String amount);

  /// No description provided for @moneyRecapDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'{date}: no spending'**
  String moneyRecapDayEmpty(String date);

  /// No description provided for @moneyPartnerButton.
  ///
  /// In en, this message translates to:
  /// **'Linked partner'**
  String get moneyPartnerButton;

  /// No description provided for @moneyLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link a partner'**
  String get moneyLinkTitle;

  /// No description provided for @moneyLinkIntro.
  ///
  /// In en, this message translates to:
  /// **'Link with one other account to see each other\'s shared spending and spend from the same budgets. Private spending stays yours.'**
  String get moneyLinkIntro;

  /// No description provided for @moneyLinkShowCode.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get moneyLinkShowCode;

  /// No description provided for @moneyLinkScanCode.
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get moneyLinkScanCode;

  /// No description provided for @moneyLinkShowHint.
  ///
  /// In en, this message translates to:
  /// **'On your partner\'s phone: Money → Link a partner → Scan code, then point it at this.'**
  String get moneyLinkShowHint;

  /// No description provided for @moneyLinkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your partner to scan…'**
  String get moneyLinkWaiting;

  /// No description provided for @moneyLinkValidFor.
  ///
  /// In en, this message translates to:
  /// **'Valid for 10 minutes'**
  String get moneyLinkValidFor;

  /// No description provided for @moneyLinkExpired.
  ///
  /// In en, this message translates to:
  /// **'This code has expired.'**
  String get moneyLinkExpired;

  /// No description provided for @moneyLinkNewCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get moneyLinkNewCode;

  /// No description provided for @moneyLinkCodeError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create a code. Check your connection and try again.'**
  String get moneyLinkCodeError;

  /// No description provided for @moneyLinkScanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at your partner\'s code.'**
  String get moneyLinkScanHint;

  /// No description provided for @moneyLinkCameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable — type the code instead.'**
  String get moneyLinkCameraError;

  /// No description provided for @moneyLinkTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Or type the code (A1B2-C3D4)'**
  String get moneyLinkTypeHint;

  /// No description provided for @moneyLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get moneyLinkButton;

  /// No description provided for @moneyLinkLinked.
  ///
  /// In en, this message translates to:
  /// **'Linked with {name}'**
  String moneyLinkLinked(String name);

  /// No description provided for @moneyLinkErrorInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Ask for a new one.'**
  String get moneyLinkErrorInvalid;

  /// No description provided for @moneyLinkErrorOwn.
  ///
  /// In en, this message translates to:
  /// **'That\'s your own code — scan your partner\'s phone.'**
  String get moneyLinkErrorOwn;

  /// No description provided for @moneyLinkErrorAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'One of you is already linked with someone. Unlink first.'**
  String get moneyLinkErrorAlreadyLinked;

  /// No description provided for @moneyLinkErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t link right now. Check your connection and try again.'**
  String get moneyLinkErrorUnknown;

  /// No description provided for @moneyPartnerSince.
  ///
  /// In en, this message translates to:
  /// **'Linked since {date}'**
  String moneyPartnerSince(String date);

  /// No description provided for @moneyPartnerExplain.
  ///
  /// In en, this message translates to:
  /// **'You see each other\'s shared spending, and it counts toward both your budgets. Private spending and income stay yours.'**
  String get moneyPartnerExplain;

  /// No description provided for @moneyPartnerUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get moneyPartnerUnlink;

  /// No description provided for @moneyPartnerUnlinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink {name}?'**
  String moneyPartnerUnlinkTitle(String name);

  /// No description provided for @moneyPartnerUnlinkBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll stop seeing each other\'s spending, and theirs stops counting toward your budgets. Nothing is deleted.'**
  String get moneyPartnerUnlinkBody;

  /// No description provided for @moneyPartnerUnlinked.
  ///
  /// In en, this message translates to:
  /// **'Unlinked'**
  String get moneyPartnerUnlinked;

  /// No description provided for @moneyPartnerUnlinkError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t unlink. Check your connection and try again.'**
  String get moneyPartnerUnlinkError;

  /// No description provided for @moneyVisibilityHeading.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get moneyVisibilityHeading;

  /// No description provided for @moneyVisibilityShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with {name}'**
  String moneyVisibilityShared(String name);

  /// No description provided for @moneyVisibilityPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get moneyVisibilityPrivate;

  /// No description provided for @moneyVisibilitySharedHint.
  ///
  /// In en, this message translates to:
  /// **'{name} sees it, and it counts toward both your budgets.'**
  String moneyVisibilitySharedHint(String name);

  /// No description provided for @moneyVisibilityPrivateHint.
  ///
  /// In en, this message translates to:
  /// **'Only you see it.'**
  String get moneyVisibilityPrivateHint;

  /// No description provided for @moneyVisibilitySharedTag.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get moneyVisibilitySharedTag;

  /// No description provided for @moneyScopeTogether.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get moneyScopeTogether;

  /// No description provided for @moneyScopeMine.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get moneyScopeMine;

  /// No description provided for @moneyTogetherTitle.
  ///
  /// In en, this message translates to:
  /// **'With {name} · this month'**
  String moneyTogetherTitle(String name);

  /// No description provided for @moneyTogetherYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get moneyTogetherYou;

  /// No description provided for @moneyTogetherPartner.
  ///
  /// In en, this message translates to:
  /// **'{name} (shared)'**
  String moneyTogetherPartner(String name);

  /// No description provided for @moneyTogetherTotal.
  ///
  /// In en, this message translates to:
  /// **'Together'**
  String get moneyTogetherTotal;

  /// No description provided for @moneyEntryAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String moneyEntryAddedBy(String name);

  /// No description provided for @moneyRecapNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get moneyRecapNet;

  /// No description provided for @moneyRecapTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Top category: {category}'**
  String moneyRecapTopCategory(String category);

  /// No description provided for @moneyMonthlyRemaining.
  ///
  /// In en, this message translates to:
  /// **'Monthly remaining'**
  String get moneyMonthlyRemaining;

  /// No description provided for @moneyDailyRemaining.
  ///
  /// In en, this message translates to:
  /// **'Daily remaining'**
  String get moneyDailyRemaining;

  /// No description provided for @moneyWeeklyRemaining.
  ///
  /// In en, this message translates to:
  /// **'Weekly remaining'**
  String get moneyWeeklyRemaining;

  /// No description provided for @moneyYearlyRemaining.
  ///
  /// In en, this message translates to:
  /// **'Yearly remaining'**
  String get moneyYearlyRemaining;

  /// No description provided for @moneyCategoryFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get moneyCategoryFood;

  /// No description provided for @moneyCategoryTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get moneyCategoryTransport;

  /// No description provided for @moneyCategoryShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get moneyCategoryShopping;

  /// No description provided for @moneyCategoryHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get moneyCategoryHealth;

  /// No description provided for @moneyCategoryEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get moneyCategoryEntertainment;

  /// No description provided for @moneyCategoryBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get moneyCategoryBills;

  /// No description provided for @moneyCategoryEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get moneyCategoryEducation;

  /// No description provided for @moneyCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get moneyCategoryTravel;

  /// No description provided for @moneyCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get moneyCategoryOther;

  /// No description provided for @moneyCategorySalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get moneyCategorySalary;

  /// No description provided for @moneyCategoryFreelance.
  ///
  /// In en, this message translates to:
  /// **'Freelance'**
  String get moneyCategoryFreelance;

  /// No description provided for @moneyCategoryInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment'**
  String get moneyCategoryInvestment;

  /// No description provided for @moneyCategoryGift.
  ///
  /// In en, this message translates to:
  /// **'Gift'**
  String get moneyCategoryGift;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSignedInFallback.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get settingsSignedInFallback;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String settingsSignedInAs(String name);

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsMorningReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning journal reminder'**
  String get settingsMorningReminderTitle;

  /// No description provided for @settingsMorningReminderTime.
  ///
  /// In en, this message translates to:
  /// **'8:00 AM'**
  String get settingsMorningReminderTime;

  /// No description provided for @settingsEveningReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Evening journal reminder'**
  String get settingsEveningReminderTitle;

  /// No description provided for @settingsEveningReminderTime.
  ///
  /// In en, this message translates to:
  /// **'10:00 PM'**
  String get settingsEveningReminderTime;

  /// No description provided for @settingsRemindersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load reminders: {error}'**
  String settingsRemindersLoadError(String error);

  /// No description provided for @settingsDriveConnectError.
  ///
  /// In en, this message translates to:
  /// **'Could not connect Drive: {error}'**
  String settingsDriveConnectError(String error);

  /// No description provided for @settingsDriveDisconnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Drive?'**
  String get settingsDriveDisconnectTitle;

  /// No description provided for @settingsDriveDisconnectBody.
  ///
  /// In en, this message translates to:
  /// **'Backups already saved to Drive are left as-is. You can reconnect and back up again at any time.'**
  String get settingsDriveDisconnectBody;

  /// No description provided for @settingsDriveDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get settingsDriveDisconnect;

  /// No description provided for @settingsBackupComplete.
  ///
  /// In en, this message translates to:
  /// **'Backup complete'**
  String get settingsBackupComplete;

  /// No description provided for @settingsBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed: {error}'**
  String settingsBackupFailed(String error);

  /// No description provided for @settingsDriveBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Drive backup'**
  String get settingsDriveBackupTitle;

  /// No description provided for @settingsDriveStatusLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load Drive status: {error}'**
  String settingsDriveStatusLoadError(String error);

  /// No description provided for @settingsConnectDrive.
  ///
  /// In en, this message translates to:
  /// **'Connect Google Drive'**
  String get settingsConnectDrive;

  /// No description provided for @settingsNoBackupsYet.
  ///
  /// In en, this message translates to:
  /// **'No backups yet'**
  String get settingsNoBackupsYet;

  /// No description provided for @settingsLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}'**
  String settingsLastBackup(String date);

  /// No description provided for @settingsPendingRecords.
  ///
  /// In en, this message translates to:
  /// **'{count} record(s) not yet backed up'**
  String settingsPendingRecords(int count);

  /// No description provided for @settingsBackUpNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get settingsBackUpNow;

  /// No description provided for @settingsDisconnectDrive.
  ///
  /// In en, this message translates to:
  /// **'Disconnect Drive'**
  String get settingsDisconnectDrive;

  /// No description provided for @settingsAutoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup monthly'**
  String get settingsAutoBackupTitle;

  /// No description provided for @settingsAutoBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs silently on the 1st of each month'**
  String get settingsAutoBackupSubtitle;

  /// No description provided for @settingsListBackupsError.
  ///
  /// In en, this message translates to:
  /// **'Could not list backups: {error}'**
  String settingsListBackupsError(String error);

  /// No description provided for @settingsNoBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backups found on Drive'**
  String get settingsNoBackupsFound;

  /// No description provided for @settingsReadBackupError.
  ///
  /// In en, this message translates to:
  /// **'Could not read backup: {error}'**
  String settingsReadBackupError(String error);

  /// No description provided for @settingsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {month} backup?'**
  String settingsImportTitle(String month);

  /// No description provided for @settingsImportBody.
  ///
  /// In en, this message translates to:
  /// **'{journals} journals, {habits} habits, {logs} logs, {tasks} tasks.\n\nThis will add data from the selected backup. Existing data will not be deleted or overwritten.'**
  String settingsImportBody(int journals, int habits, int logs, int tasks);

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImport;

  /// No description provided for @settingsImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get settingsImporting;

  /// No description provided for @settingsImportCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get settingsImportCompleteTitle;

  /// No description provided for @settingsImportCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Added {journals} journals, {habits} habits, {logs} logs, {tasks} tasks, {money} money entries.\nSkipped {skipped} already-existing record(s).'**
  String settingsImportCompleteBody(
    int journals,
    int habits,
    int logs,
    int tasks,
    int money,
    int skipped,
  );

  /// No description provided for @settingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String settingsImportFailed(String error);

  /// No description provided for @settingsDriveRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Drive restore'**
  String get settingsDriveRestoreTitle;

  /// No description provided for @settingsImportFromDrive.
  ///
  /// In en, this message translates to:
  /// **'Import from Drive'**
  String get settingsImportFromDrive;

  /// No description provided for @settingsDebugTitle.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get settingsDebugTitle;

  /// No description provided for @settingsDebugTestScheduled.
  ///
  /// In en, this message translates to:
  /// **'Test notification scheduled for {time}. Leave the app — you don\'t need to keep it open.'**
  String settingsDebugTestScheduled(String time);

  /// No description provided for @settingsDebugTestError.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule test notification: {error}'**
  String settingsDebugTestError(String error);

  /// No description provided for @settingsDebugScheduling.
  ///
  /// In en, this message translates to:
  /// **'Scheduling…'**
  String get settingsDebugScheduling;

  /// No description provided for @settingsDebugScheduleTest.
  ///
  /// In en, this message translates to:
  /// **'Schedule test notification (5 min)'**
  String get settingsDebugScheduleTest;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks & Routines'**
  String get navTasks;

  /// No description provided for @navJournal.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get navJournal;

  /// No description provided for @navMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// No description provided for @navAi.
  ///
  /// In en, this message translates to:
  /// **'AI Lab'**
  String get navAi;

  /// No description provided for @writeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get writeButtonLabel;

  /// No description provided for @writeNewJournalEntry.
  ///
  /// In en, this message translates to:
  /// **'Write journal'**
  String get writeNewJournalEntry;

  /// No description provided for @writeNewTask.
  ///
  /// In en, this message translates to:
  /// **'Do new task'**
  String get writeNewTask;

  /// No description provided for @writeNewHabit.
  ///
  /// In en, this message translates to:
  /// **'Build new routine'**
  String get writeNewHabit;

  /// No description provided for @writeNewMoneyEntry.
  ///
  /// In en, this message translates to:
  /// **'Record spending'**
  String get writeNewMoneyEntry;

  /// No description provided for @writeTodayPlan.
  ///
  /// In en, this message translates to:
  /// **'Write today\'s plan'**
  String get writeTodayPlan;

  /// No description provided for @writeReviewToday.
  ///
  /// In en, this message translates to:
  /// **'Review today'**
  String get writeReviewToday;

  /// No description provided for @writeGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude journal'**
  String get writeGratitude;

  /// No description provided for @writeAddSpending.
  ///
  /// In en, this message translates to:
  /// **'Add spending'**
  String get writeAddSpending;

  /// No description provided for @writeAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get writeAddIncome;

  /// No description provided for @budgetCardAddSpending.
  ///
  /// In en, this message translates to:
  /// **'Add spending'**
  String get budgetCardAddSpending;

  /// No description provided for @budgetCardAddIncome.
  ///
  /// In en, this message translates to:
  /// **'Add income'**
  String get budgetCardAddIncome;

  /// No description provided for @sharedUnsyncedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get sharedUnsyncedLabel;

  /// No description provided for @moneyAdviceButton.
  ///
  /// In en, this message translates to:
  /// **'AI advice'**
  String get moneyAdviceButton;

  /// No description provided for @moneyAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'AI spending advice'**
  String get moneyAdviceTitle;

  /// No description provided for @moneyAdviceLoading.
  ///
  /// In en, this message translates to:
  /// **'Looking at your spending...'**
  String get moneyAdviceLoading;

  /// No description provided for @moneyAdviceSummary.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get moneyAdviceSummary;

  /// No description provided for @moneyAdviceInsights.
  ///
  /// In en, this message translates to:
  /// **'Where your money goes'**
  String get moneyAdviceInsights;

  /// No description provided for @moneyAdviceTips.
  ///
  /// In en, this message translates to:
  /// **'How to save'**
  String get moneyAdviceTips;

  /// No description provided for @moneyAdviceNoEntries.
  ///
  /// In en, this message translates to:
  /// **'Add some spending or income first to get advice.'**
  String get moneyAdviceNoEntries;

  /// No description provided for @moneyAdviceUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the AI\'s advice. Try again.'**
  String get moneyAdviceUnreadable;

  /// No description provided for @moneyAdviceDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Experimental AI advice. Use as a guide only, not financial advice.'**
  String get moneyAdviceDisclaimer;

  /// Gemini prompt (not shown to the user). Written in the app language so Gemini replies in it. {data} is the user's money summary.
  ///
  /// In en, this message translates to:
  /// **'You are a friendly personal finance advisor. Below is a summary of the user\'s recorded spending and income.\n\n{data}\n\nAnalyze where most of their spending comes from, and how they can save and optimize it. Bills (weekly, monthly or yearly) are planned fixed costs; everyday spending is the flexible part, so aim most saving tips at everyday spending and treat bills as things to review or renegotiate, not cut day to day. If budgets are listed, say how the spending compares to them, using the amount counted toward each budget. If a partner is linked, their shared spending counts toward the user\'s budgets too: account for it, and where it fits, give a tip about spending together; never blame the partner. Advice is for the user, so don\'t tell them how to handle the partner\'s private finances.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly these keys:\n\"summary\": a string of two or three sentences on the overall picture,\n\"spendingInsights\": an array of 2 to 4 strings, each about one top spending category, with its amount and share of total spending,\n\"savingTips\": an array of 3 to 5 strings, each a concrete, actionable tip to save or optimize spending, specific to this data.'**
  String moneyAdvicePrompt(String data);

  /// No description provided for @notifMoneyAdviceProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing your spending advice…'**
  String get notifMoneyAdviceProgressTitle;

  /// No description provided for @notifMoneyAdviceProgressChannelName.
  ///
  /// In en, this message translates to:
  /// **'AI advice progress'**
  String get notifMoneyAdviceProgressChannelName;

  /// No description provided for @notifMoneyAdviceProgressChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows while AI is working on your spending advice'**
  String get notifMoneyAdviceProgressChannelDescription;

  /// No description provided for @notifMoneyAdviceFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Spending advice failed'**
  String get notifMoneyAdviceFailedTitle;

  /// No description provided for @notifMoneyAdviceResultChannelName.
  ///
  /// In en, this message translates to:
  /// **'AI advice result'**
  String get notifMoneyAdviceResultChannelName;

  /// No description provided for @notifMoneyAdviceResultChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Spending advice that failed after retrying'**
  String get notifMoneyAdviceResultChannelDescription;

  /// No description provided for @moneyAdviceInProgress.
  ///
  /// In en, this message translates to:
  /// **'Still working on your advice — it\'s shown at the top of the screen.'**
  String get moneyAdviceInProgress;

  /// No description provided for @recapBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month} recap is ready'**
  String recapBannerTitle(String month);

  /// No description provided for @recapBannerTitleSoFar.
  ///
  /// In en, this message translates to:
  /// **'{month} is almost over — see your recap'**
  String recapBannerTitleSoFar(String month);

  /// No description provided for @recapBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Routines, tasks, cashflow and AI at a glance'**
  String get recapBannerSubtitle;

  /// No description provided for @recapClose.
  ///
  /// In en, this message translates to:
  /// **'Close recap'**
  String get recapClose;

  /// No description provided for @recapLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your recap. Try again later.'**
  String get recapLoadError;

  /// No description provided for @recapDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get recapDone;

  /// No description provided for @recapIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month}'**
  String recapIntroTitle(String month);

  /// No description provided for @recapIntroSoFarTitle.
  ///
  /// In en, this message translates to:
  /// **'Your {month} so far'**
  String recapIntroSoFarTitle(String month);

  /// No description provided for @recapIntroLabel.
  ///
  /// In en, this message translates to:
  /// **'monthly recap'**
  String get recapIntroLabel;

  /// No description provided for @recapIntroMotivation.
  ///
  /// In en, this message translates to:
  /// **'Every small step you took this month counted. Let\'s look back at them together.'**
  String get recapIntroMotivation;

  /// No description provided for @recapTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get recapTapHint;

  /// No description provided for @recapRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get recapRoutinesTitle;

  /// No description provided for @recapRoutinesHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'routine check-ins'**
  String get recapRoutinesHeroLabel;

  /// No description provided for @recapStatCompletion.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get recapStatCompletion;

  /// No description provided for @recapStatPerfectDays.
  ///
  /// In en, this message translates to:
  /// **'Perfect days'**
  String get recapStatPerfectDays;

  /// No description provided for @recapStatLongestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get recapStatLongestStreak;

  /// No description provided for @recapStatTopRoutine.
  ///
  /// In en, this message translates to:
  /// **'Top routine'**
  String get recapStatTopRoutine;

  /// No description provided for @recapPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String recapPercent(int percent);

  /// No description provided for @recapDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String recapDays(int count);

  /// No description provided for @recapRoutinesGreat.
  ///
  /// In en, this message translates to:
  /// **'Incredible consistency! You\'re building routines that last — keep the chain going.'**
  String get recapRoutinesGreat;

  /// No description provided for @recapRoutinesGood.
  ///
  /// In en, this message translates to:
  /// **'Solid month! You showed up more often than not. One more push and next month is your best yet.'**
  String get recapRoutinesGood;

  /// No description provided for @recapRoutinesStarting.
  ///
  /// In en, this message translates to:
  /// **'Every check-in counts. Pick one routine to focus on and watch it grow.'**
  String get recapRoutinesStarting;

  /// No description provided for @recapRoutinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No routines yet. Start one tiny habit next month — two minutes a day is enough.'**
  String get recapRoutinesEmpty;

  /// No description provided for @recapTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get recapTasksTitle;

  /// No description provided for @recapTasksHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'tasks completed'**
  String get recapTasksHeroLabel;

  /// No description provided for @recapStatAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get recapStatAdded;

  /// No description provided for @recapStatStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get recapStatStillOpen;

  /// No description provided for @recapTasksGreat.
  ///
  /// In en, this message translates to:
  /// **'You crushed your to-do list! That momentum is yours to keep.'**
  String get recapTasksGreat;

  /// No description provided for @recapTasksGood.
  ///
  /// In en, this message translates to:
  /// **'Great progress — you got most things done. Keep that rhythm going.'**
  String get recapTasksGood;

  /// No description provided for @recapTasksStarting.
  ///
  /// In en, this message translates to:
  /// **'Some tasks slipped, and that\'s okay. Start next month with just one thing a day.'**
  String get recapTasksStarting;

  /// No description provided for @recapTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'A fresh list awaits. Jot down one thing you want to get done next month.'**
  String get recapTasksEmpty;

  /// No description provided for @recapMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashflow'**
  String get recapMoneyTitle;

  /// No description provided for @recapMoneyHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'spent'**
  String get recapMoneyHeroLabel;

  /// No description provided for @recapStatIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get recapStatIncome;

  /// No description provided for @recapStatNet.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get recapStatNet;

  /// No description provided for @recapStatNoSpendDays.
  ///
  /// In en, this message translates to:
  /// **'No-spend days'**
  String get recapStatNoSpendDays;

  /// No description provided for @recapStatTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Top spending'**
  String get recapStatTopCategory;

  /// No description provided for @recapStatBudgetUsed.
  ///
  /// In en, this message translates to:
  /// **'Budget used'**
  String get recapStatBudgetUsed;

  /// No description provided for @recapMoneyGreat.
  ///
  /// In en, this message translates to:
  /// **'Nicely done — you kept your spending in check. Future you says thanks!'**
  String get recapMoneyGreat;

  /// No description provided for @recapMoneyGood.
  ///
  /// In en, this message translates to:
  /// **'You earned more than you spent. Keep tracking and the savings will follow.'**
  String get recapMoneyGood;

  /// No description provided for @recapMoneyStarting.
  ///
  /// In en, this message translates to:
  /// **'Spending ran ahead this month. Noticing is the first step — and you\'re already tracking it.'**
  String get recapMoneyStarting;

  /// No description provided for @recapMoneyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged yet. Try tracking every spend next month — it\'s eye-opening.'**
  String get recapMoneyEmpty;

  /// No description provided for @recapAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Lab'**
  String get recapAiTitle;

  /// No description provided for @recapAiHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'food scans'**
  String get recapAiHeroLabel;

  /// No description provided for @recapStatAvgCalories.
  ///
  /// In en, this message translates to:
  /// **'Avg. per scan'**
  String get recapStatAvgCalories;

  /// No description provided for @recapStatTotalCalories.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get recapStatTotalCalories;

  /// No description provided for @recapStatTopFood.
  ///
  /// In en, this message translates to:
  /// **'Most scanned'**
  String get recapStatTopFood;

  /// No description provided for @recapKcal.
  ///
  /// In en, this message translates to:
  /// **'{count} kcal'**
  String recapKcal(int count);

  /// No description provided for @recapAiGreat.
  ///
  /// In en, this message translates to:
  /// **'You\'re a mindful eater! Knowing what\'s on your plate is a superpower.'**
  String get recapAiGreat;

  /// No description provided for @recapAiGood.
  ///
  /// In en, this message translates to:
  /// **'Nice curiosity! Keep scanning to learn more about what fuels you.'**
  String get recapAiGood;

  /// No description provided for @recapAiStarting.
  ///
  /// In en, this message translates to:
  /// **'A great start. Try scanning a meal a day to spot your patterns.'**
  String get recapAiStarting;

  /// No description provided for @recapAiEmpty.
  ///
  /// In en, this message translates to:
  /// **'Haven\'t tried the AI Lab yet? Snap your next meal and see what\'s inside.'**
  String get recapAiEmpty;

  /// No description provided for @recapAiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your AI scans — check your connection and open the recap again.'**
  String get recapAiUnavailable;

  /// No description provided for @recapOutroTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep going!'**
  String get recapOutroTitle;

  /// No description provided for @recapOutroLabel.
  ///
  /// In en, this message translates to:
  /// **'you\'ve got this'**
  String get recapOutroLabel;

  /// No description provided for @recapOutroBody.
  ///
  /// In en, this message translates to:
  /// **'Small steps every day add up to big changes. Here\'s to an even better {month}.'**
  String recapOutroBody(String month);

  /// No description provided for @recapOutroSoFarBody.
  ///
  /// In en, this message translates to:
  /// **'There\'s still time left this month — finish strong, one small step at a time.'**
  String get recapOutroSoFarBody;

  /// No description provided for @settingsRecapRevisit.
  ///
  /// In en, this message translates to:
  /// **'Revisit a monthly recap'**
  String get settingsRecapRevisit;

  /// No description provided for @settingsRecapRevisitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Replay any of the last 12 months'**
  String get settingsRecapRevisitSubtitle;

  /// No description provided for @settingsRecapPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a month'**
  String get settingsRecapPickerTitle;

  /// No description provided for @settingsRecapSoFar.
  ///
  /// In en, this message translates to:
  /// **'{month} (so far)'**
  String settingsRecapSoFar(String month);

  /// No description provided for @settingsGlassStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Glass style'**
  String get settingsGlassStyleTitle;

  /// No description provided for @settingsGlassStyleLiquid.
  ///
  /// In en, this message translates to:
  /// **'Liquid glass'**
  String get settingsGlassStyleLiquid;

  /// No description provided for @settingsGlassStyleLiquidBody.
  ///
  /// In en, this message translates to:
  /// **'Refracting glass with fluid, springy animations'**
  String get settingsGlassStyleLiquidBody;

  /// No description provided for @settingsGlassStyleFrosted.
  ///
  /// In en, this message translates to:
  /// **'Frosted glass'**
  String get settingsGlassStyleFrosted;

  /// No description provided for @settingsGlassStyleFrostedBody.
  ///
  /// In en, this message translates to:
  /// **'The classic blurred look, lighter on older phones'**
  String get settingsGlassStyleFrostedBody;

  /// No description provided for @settingsBackgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get settingsBackgroundTitle;

  /// No description provided for @settingsBackgroundDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsBackgroundDefault;

  /// No description provided for @settingsBackgroundCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom photo'**
  String get settingsBackgroundCustom;

  /// No description provided for @settingsBackgroundChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get settingsBackgroundChoose;

  /// No description provided for @settingsBackgroundReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsBackgroundReset;

  /// No description provided for @settingsBackgroundUpdated.
  ///
  /// In en, this message translates to:
  /// **'Background updated'**
  String get settingsBackgroundUpdated;

  /// No description provided for @settingsBackgroundError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the background: {error}'**
  String settingsBackgroundError(String error);

  /// No description provided for @exerciseHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get exerciseHistory;

  /// No description provided for @exerciseShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({count} more)'**
  String exerciseShowAll(int count);

  /// No description provided for @exerciseShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get exerciseShowLess;

  /// No description provided for @exerciseBreathingSection.
  ///
  /// In en, this message translates to:
  /// **'Breathing exercise'**
  String get exerciseBreathingSection;

  /// No description provided for @exerciseActivitySection.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get exerciseActivitySection;

  /// No description provided for @breathingEqualName.
  ///
  /// In en, this message translates to:
  /// **'Equal Breathing'**
  String get breathingEqualName;

  /// No description provided for @breathingEqualDescription.
  ///
  /// In en, this message translates to:
  /// **'Inhale and release for the same count to steady your mind.'**
  String get breathingEqualDescription;

  /// No description provided for @breathingBoxName.
  ///
  /// In en, this message translates to:
  /// **'Box Breathing'**
  String get breathingBoxName;

  /// No description provided for @breathingBoxDescription.
  ///
  /// In en, this message translates to:
  /// **'Four equal sides — inhale, hold, release, hold. Great for focus.'**
  String get breathingBoxDescription;

  /// No description provided for @breathing478Name.
  ///
  /// In en, this message translates to:
  /// **'4-7-8 Breathing'**
  String get breathing478Name;

  /// No description provided for @breathing478Description.
  ///
  /// In en, this message translates to:
  /// **'A long hold and a slow release to help you unwind or fall asleep.'**
  String get breathing478Description;

  /// No description provided for @breathingHoldTestName.
  ///
  /// In en, this message translates to:
  /// **'Breath Holding Test'**
  String get breathingHoldTestName;

  /// No description provided for @breathingHoldTestDescription.
  ///
  /// In en, this message translates to:
  /// **'Breathe in, then hold for as long as you comfortably can. Tap Release when you\'re done.'**
  String get breathingHoldTestDescription;

  /// No description provided for @breathingCustomName.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get breathingCustomName;

  /// No description provided for @breathingCustomDescription.
  ///
  /// In en, this message translates to:
  /// **'Set your own count for each step.'**
  String get breathingCustomDescription;

  /// No description provided for @breathingPatternStep.
  ///
  /// In en, this message translates to:
  /// **'{phase} {seconds}s'**
  String breathingPatternStep(String phase, int seconds);

  /// No description provided for @breathingPatternStepOpen.
  ///
  /// In en, this message translates to:
  /// **'{phase} as long as you can'**
  String breathingPatternStepOpen(String phase);

  /// No description provided for @breathingPhaseInhale.
  ///
  /// In en, this message translates to:
  /// **'Inhale'**
  String get breathingPhaseInhale;

  /// No description provided for @breathingPhaseHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get breathingPhaseHold;

  /// No description provided for @breathingPhaseExhale.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get breathingPhaseExhale;

  /// No description provided for @breathingPhaseRest.
  ///
  /// In en, this message translates to:
  /// **'Breathe normally'**
  String get breathingPhaseRest;

  /// No description provided for @breathingStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get breathingStart;

  /// No description provided for @breathingPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get breathingPause;

  /// No description provided for @breathingResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get breathingResume;

  /// No description provided for @breathingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get breathingFinish;

  /// No description provided for @breathingReleaseButton.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get breathingReleaseButton;

  /// No description provided for @breathingReady.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get breathingReady;

  /// No description provided for @breathingPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get breathingPaused;

  /// No description provided for @breathingElapsed.
  ///
  /// In en, this message translates to:
  /// **'Time elapsed'**
  String get breathingElapsed;

  /// No description provided for @breathingCycles.
  ///
  /// In en, this message translates to:
  /// **'Cycles'**
  String get breathingCycles;

  /// No description provided for @breathingBestHold.
  ///
  /// In en, this message translates to:
  /// **'Best hold'**
  String get breathingBestHold;

  /// No description provided for @breathingSessionSaved.
  ///
  /// In en, this message translates to:
  /// **'Session saved · {duration} · {cycles, plural, =1{1 cycle} other{{cycles} cycles}}'**
  String breathingSessionSaved(String duration, int cycles);

  /// No description provided for @breathingSessionTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short to save — sessions under 10 seconds aren\'t counted.'**
  String get breathingSessionTooShort;

  /// No description provided for @breathingSaveError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the session: {error}'**
  String breathingSaveError(String error);

  /// No description provided for @breathingSoundTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sound settings'**
  String get breathingSoundTooltip;

  /// No description provided for @breathingBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get breathingBackTooltip;

  /// No description provided for @soundSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get soundSettingsTitle;

  /// No description provided for @soundVoiceGuide.
  ///
  /// In en, this message translates to:
  /// **'Voice guide'**
  String get soundVoiceGuide;

  /// No description provided for @soundVoiceGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Says each step out loud: inhale, hold, release'**
  String get soundVoiceGuideSubtitle;

  /// No description provided for @soundVoiceVolume.
  ///
  /// In en, this message translates to:
  /// **'Voice volume'**
  String get soundVoiceVolume;

  /// No description provided for @soundAmbience.
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get soundAmbience;

  /// No description provided for @soundAmbienceVolume.
  ///
  /// In en, this message translates to:
  /// **'Ambience volume'**
  String get soundAmbienceVolume;

  /// No description provided for @ambienceNone.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get ambienceNone;

  /// No description provided for @ambienceRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get ambienceRain;

  /// No description provided for @ambienceOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get ambienceOcean;

  /// No description provided for @ambienceWind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get ambienceWind;

  /// No description provided for @ambienceDrone.
  ///
  /// In en, this message translates to:
  /// **'Calm drone'**
  String get ambienceDrone;

  /// No description provided for @customPatternTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize breathing'**
  String get customPatternTitle;

  /// No description provided for @customPatternHoldAfter.
  ///
  /// In en, this message translates to:
  /// **'Hold after release'**
  String get customPatternHoldAfter;

  /// No description provided for @customPatternSave.
  ///
  /// In en, this message translates to:
  /// **'Save pattern'**
  String get customPatternSave;

  /// No description provided for @customPatternEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit pattern'**
  String get customPatternEdit;

  /// No description provided for @customPatternSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String customPatternSeconds(int seconds);

  /// No description provided for @customPatternCycle.
  ///
  /// In en, this message translates to:
  /// **'One cycle: {seconds}s'**
  String customPatternCycle(int seconds);

  /// No description provided for @customPatternDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease {step}'**
  String customPatternDecrease(String step);

  /// No description provided for @customPatternIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase {step}'**
  String customPatternIncrease(String step);

  /// No description provided for @exerciseStatSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get exerciseStatSessions;

  /// No description provided for @exerciseStatTimeSpent.
  ///
  /// In en, this message translates to:
  /// **'Time spent'**
  String get exerciseStatTimeSpent;

  /// No description provided for @exerciseStatStreak.
  ///
  /// In en, this message translates to:
  /// **'Day streak'**
  String get exerciseStatStreak;

  /// No description provided for @exerciseDurationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String exerciseDurationHours(int hours, int minutes);

  /// No description provided for @exerciseDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m'**
  String exerciseDurationMinutes(int minutes);

  /// No description provided for @exerciseDurationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String exerciseDurationSeconds(int seconds);

  /// No description provided for @exerciseCalendarDay.
  ///
  /// In en, this message translates to:
  /// **'{date}: {sessions, plural, =1{1 session} other{{sessions} sessions}} · {duration}'**
  String exerciseCalendarDay(String date, int sessions, String duration);

  /// No description provided for @exerciseCalendarDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'{date}: no sessions'**
  String exerciseCalendarDayEmpty(String date);

  /// No description provided for @exerciseCalendarMonth.
  ///
  /// In en, this message translates to:
  /// **'This month: {sessions, plural, =1{1 session} other{{sessions} sessions}} · {duration}'**
  String exerciseCalendarMonth(int sessions, String duration);

  /// No description provided for @exerciseCalendarPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get exerciseCalendarPrevious;

  /// No description provided for @exerciseCalendarNext.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get exerciseCalendarNext;

  /// No description provided for @moodHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get moodHappy;

  /// No description provided for @moodNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get moodNeutral;

  /// No description provided for @moodSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get moodSad;

  /// No description provided for @moodAnxious.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get moodAnxious;

  /// No description provided for @moodExcited.
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get moodExcited;

  /// No description provided for @journalTypeReview.
  ///
  /// In en, this message translates to:
  /// **'Today review'**
  String get journalTypeReview;

  /// No description provided for @journalTypePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get journalTypePlan;

  /// No description provided for @journalTypeGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get journalTypeGratitude;

  /// No description provided for @journalTypeReviewHint.
  ///
  /// In en, this message translates to:
  /// **'How did today go?'**
  String get journalTypeReviewHint;

  /// No description provided for @journalTypePlanHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to get done today?'**
  String get journalTypePlanHint;

  /// No description provided for @journalTypeGratitudeHint.
  ///
  /// In en, this message translates to:
  /// **'What are you grateful for today?'**
  String get journalTypeGratitudeHint;

  /// No description provided for @mindfulnessTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get mindfulnessTabTitle;

  /// No description provided for @journalTodaySection.
  ///
  /// In en, this message translates to:
  /// **'Today\'s journal'**
  String get journalTodaySection;

  /// No description provided for @journalWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get journalWrite;

  /// No description provided for @journalHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Journal history'**
  String get journalHistoryTitle;

  /// No description provided for @journalHistoryMonthEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries this month'**
  String get journalHistoryMonthEmpty;

  /// No description provided for @journalHistoryDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'{date}: no entries'**
  String journalHistoryDayEmpty(String date);

  /// No description provided for @exerciseActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise activity'**
  String get exerciseActivityTitle;

  /// No description provided for @homeAddTodo.
  ///
  /// In en, this message translates to:
  /// **'Add todo'**
  String get homeAddTodo;

  /// No description provided for @homeAddRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add routine'**
  String get homeAddRoutine;

  /// No description provided for @homeSectionMindfulness.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get homeSectionMindfulness;

  /// No description provided for @homeMindfulBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Breathing exercise'**
  String get homeMindfulBreathingTitle;

  /// No description provided for @homeMindfulBreathingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Slow down with a guided breath.'**
  String get homeMindfulBreathingSubtitle;

  /// No description provided for @homeMindfulBreathingAction.
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get homeMindfulBreathingAction;

  /// No description provided for @breathingPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a breathing exercise'**
  String get breathingPickerTitle;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your day, a little more mindful.'**
  String get loginTagline;

  /// No description provided for @loginFeatureJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily journal'**
  String get loginFeatureJournalTitle;

  /// No description provided for @loginFeatureJournalBody.
  ///
  /// In en, this message translates to:
  /// **'Plan your morning, review your evening, and note what you\'re grateful for.'**
  String get loginFeatureJournalBody;

  /// No description provided for @loginFeatureRoutinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks & routines'**
  String get loginFeatureRoutinesTitle;

  /// No description provided for @loginFeatureRoutinesBody.
  ///
  /// In en, this message translates to:
  /// **'Build routines that stick and tick off tasks, with reminders that keep you on track.'**
  String get loginFeatureRoutinesBody;

  /// No description provided for @loginFeatureMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful spending'**
  String get loginFeatureMoneyTitle;

  /// No description provided for @loginFeatureMoneyBody.
  ///
  /// In en, this message translates to:
  /// **'Record spending and income, and see how much of your budget is left.'**
  String get loginFeatureMoneyBody;

  /// No description provided for @loginFeatureBreathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided breathing'**
  String get loginFeatureBreathingTitle;

  /// No description provided for @loginFeatureBreathingBody.
  ///
  /// In en, this message translates to:
  /// **'Slow down with breathing exercises, a voice guide, and calming ambience.'**
  String get loginFeatureBreathingBody;

  /// No description provided for @loginFeatureAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI food check'**
  String get loginFeatureAiTitle;

  /// No description provided for @loginFeatureAiBody.
  ///
  /// In en, this message translates to:
  /// **'Snap a photo of your meal for a quick nutrition estimate.'**
  String get loginFeatureAiBody;

  /// No description provided for @loginFeatureRecapTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly recap'**
  String get loginFeatureRecapTitle;

  /// No description provided for @loginFeatureRecapBody.
  ///
  /// In en, this message translates to:
  /// **'Look back on your month, story-style, and keep the streak going.'**
  String get loginFeatureRecapBody;

  /// No description provided for @weatherSunny.
  ///
  /// In en, this message translates to:
  /// **'Bright'**
  String get weatherSunny;

  /// No description provided for @weatherPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get weatherPartlyCloudy;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get weatherCloudy;

  /// No description provided for @weatherFoggy.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get weatherFoggy;

  /// No description provided for @weatherRainy.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get weatherRainy;

  /// No description provided for @weatherStormy.
  ///
  /// In en, this message translates to:
  /// **'Tense'**
  String get weatherStormy;

  /// No description provided for @weatherReplySunny.
  ///
  /// In en, this message translates to:
  /// **'Soak it up.'**
  String get weatherReplySunny;

  /// No description provided for @weatherReplyPartlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'A bit of everything — that\'s okay.'**
  String get weatherReplyPartlyCloudy;

  /// No description provided for @weatherReplyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Flat days count too.'**
  String get weatherReplyCloudy;

  /// No description provided for @weatherReplyFoggy.
  ///
  /// In en, this message translates to:
  /// **'Go easy. Rest is allowed.'**
  String get weatherReplyFoggy;

  /// No description provided for @weatherReplyRainy.
  ///
  /// In en, this message translates to:
  /// **'Rain passes. Be gentle with yourself.'**
  String get weatherReplyRainy;

  /// No description provided for @weatherReplyStormy.
  ///
  /// In en, this message translates to:
  /// **'Storms pass. One breath at a time.'**
  String get weatherReplyStormy;

  /// No description provided for @checkinTagSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get checkinTagSleep;

  /// No description provided for @checkinTagWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get checkinTagWork;

  /// No description provided for @checkinTagFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get checkinTagFamily;

  /// No description provided for @checkinTagFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get checkinTagFriends;

  /// No description provided for @checkinTagHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get checkinTagHealth;

  /// No description provided for @checkinTagFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get checkinTagFood;

  /// No description provided for @checkinTagMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get checkinTagMoney;

  /// No description provided for @checkinTagMeTime.
  ///
  /// In en, this message translates to:
  /// **'Me time'**
  String get checkinTagMeTime;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s the weather inside?'**
  String get checkInTitle;

  /// No description provided for @checkInBehindIt.
  ///
  /// In en, this message translates to:
  /// **'What\'s behind it?'**
  String get checkInBehindIt;

  /// No description provided for @checkInNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else? (optional)'**
  String get checkInNoteHint;

  /// No description provided for @checkInSave.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkInSave;

  /// No description provided for @checkInTryPause.
  ///
  /// In en, this message translates to:
  /// **'Try a 1-minute pause'**
  String get checkInTryPause;

  /// No description provided for @checkInSaved.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get checkInSaved;

  /// No description provided for @checkInDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this check-in?'**
  String get checkInDeleteTitle;

  /// No description provided for @checkInDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get checkInDeleteBody;

  /// No description provided for @checkInDeleteError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete. Check your connection and try again.'**
  String get checkInDeleteError;

  /// No description provided for @innerWeatherTitle.
  ///
  /// In en, this message translates to:
  /// **'Inner weather'**
  String get innerWeatherTitle;

  /// No description provided for @innerWeatherPrompt.
  ///
  /// In en, this message translates to:
  /// **'How\'s the weather inside?'**
  String get innerWeatherPrompt;

  /// No description provided for @innerWeatherPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A two-second check-in'**
  String get innerWeatherPromptSubtitle;

  /// No description provided for @innerWeatherToday.
  ///
  /// In en, this message translates to:
  /// **'Today\'s forecast'**
  String get innerWeatherToday;

  /// No description provided for @innerWeatherWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get innerWeatherWeek;

  /// No description provided for @innerWeatherAgain.
  ///
  /// In en, this message translates to:
  /// **'Check in again'**
  String get innerWeatherAgain;

  /// No description provided for @innerWeatherAt.
  ///
  /// In en, this message translates to:
  /// **'{weather} at {time}'**
  String innerWeatherAt(String weather, String time);

  /// No description provided for @innerWeatherNone.
  ///
  /// In en, this message translates to:
  /// **'No check-in'**
  String get innerWeatherNone;

  /// No description provided for @homeMindfulPauseTitle.
  ///
  /// In en, this message translates to:
  /// **'1-minute pause'**
  String get homeMindfulPauseTitle;

  /// No description provided for @homeMindfulPauseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reset in a minute'**
  String get homeMindfulPauseSubtitle;

  /// No description provided for @homeMindfulPauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get homeMindfulPauseAction;

  /// No description provided for @writeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get writeCheckIn;

  /// No description provided for @intentionPickTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a word for today'**
  String get intentionPickTitle;

  /// No description provided for @intentionTodayPill.
  ///
  /// In en, this message translates to:
  /// **'Today\'s word · {word}'**
  String intentionTodayPill(String word);

  /// No description provided for @intentionReflectPill.
  ///
  /// In en, this message translates to:
  /// **'Did you live \"{word}\" today?'**
  String intentionReflectPill(String word);

  /// No description provided for @intentionSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise me'**
  String get intentionSurprise;

  /// No description provided for @intentionOwnHint.
  ///
  /// In en, this message translates to:
  /// **'Or write your own'**
  String get intentionOwnHint;

  /// No description provided for @intentionSet.
  ///
  /// In en, this message translates to:
  /// **'Set word'**
  String get intentionSet;

  /// No description provided for @intentionReflectTitle.
  ///
  /// In en, this message translates to:
  /// **'Did you live it?'**
  String get intentionReflectTitle;

  /// No description provided for @intentionLived.
  ///
  /// In en, this message translates to:
  /// **'Yes!'**
  String get intentionLived;

  /// No description provided for @intentionPartly.
  ///
  /// In en, this message translates to:
  /// **'A little'**
  String get intentionPartly;

  /// No description provided for @intentionNotToday.
  ///
  /// In en, this message translates to:
  /// **'Not today'**
  String get intentionNotToday;

  /// No description provided for @intentionReplyLived.
  ///
  /// In en, this message translates to:
  /// **'Lovely. Keep it close tomorrow too.'**
  String get intentionReplyLived;

  /// No description provided for @intentionReplyPartly.
  ///
  /// In en, this message translates to:
  /// **'A little counts.'**
  String get intentionReplyPartly;

  /// No description provided for @intentionReplyNotToday.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s a new word.'**
  String get intentionReplyNotToday;

  /// No description provided for @intentionChange.
  ///
  /// In en, this message translates to:
  /// **'Change word'**
  String get intentionChange;

  /// No description provided for @intentionSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Patient|Present|Kind|Brave|Gentle|Focused|Curious|Grateful|Calm|Playful|Honest|Steady'**
  String get intentionSuggestions;

  /// No description provided for @settingsMindfulBellTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful bell'**
  String get settingsMindfulBellTitle;

  /// No description provided for @settingsMindfulBellOff.
  ///
  /// In en, this message translates to:
  /// **'A gentle pause a few times a day'**
  String get settingsMindfulBellOff;

  /// No description provided for @settingsMindfulBellOn.
  ///
  /// In en, this message translates to:
  /// **'{count}× a day, between 9:00 and 20:00'**
  String settingsMindfulBellOn(int count);

  /// No description provided for @settingsMindfulBellCount.
  ///
  /// In en, this message translates to:
  /// **'{count}× a day'**
  String settingsMindfulBellCount(int count);

  /// No description provided for @notifMindfulBellChannelName.
  ///
  /// In en, this message translates to:
  /// **'Mindful bell'**
  String get notifMindfulBellChannelName;

  /// No description provided for @notifMindfulBellChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Gentle pauses during the day'**
  String get notifMindfulBellChannelDescription;

  /// No description provided for @notifMindfulBellTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful bell'**
  String get notifMindfulBellTitle;

  /// No description provided for @bellPromptBreaths.
  ///
  /// In en, this message translates to:
  /// **'Pause. Take three slow breaths.'**
  String get bellPromptBreaths;

  /// No description provided for @bellPromptHear.
  ///
  /// In en, this message translates to:
  /// **'What can you hear right now?'**
  String get bellPromptHear;

  /// No description provided for @bellPromptShoulders.
  ///
  /// In en, this message translates to:
  /// **'Unclench your jaw. Drop your shoulders.'**
  String get bellPromptShoulders;

  /// No description provided for @bellPromptFeet.
  ///
  /// In en, this message translates to:
  /// **'Feel your feet on the ground.'**
  String get bellPromptFeet;

  /// No description provided for @bellPromptBeauty.
  ///
  /// In en, this message translates to:
  /// **'Look up. Find one thing that\'s beautiful.'**
  String get bellPromptBeauty;

  /// No description provided for @pauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Take a pause'**
  String get pauseTitle;

  /// No description provided for @pauseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One minute. Nothing to get right.'**
  String get pauseSubtitle;

  /// No description provided for @pauseBreathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Three breaths'**
  String get pauseBreathsTitle;

  /// No description provided for @pauseBreathsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'About 30 seconds'**
  String get pauseBreathsSubtitle;

  /// No description provided for @pauseGroundingTitle.
  ///
  /// In en, this message translates to:
  /// **'5-4-3-2-1'**
  String get pauseGroundingTitle;

  /// No description provided for @pauseStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get pauseStartAction;

  /// No description provided for @pauseGroundingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Come back to your senses'**
  String get pauseGroundingSubtitle;

  /// No description provided for @pauseBodyTitle.
  ///
  /// In en, this message translates to:
  /// **'Body check'**
  String get pauseBodyTitle;

  /// No description provided for @pauseBodySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Soften from head to toe'**
  String get pauseBodySubtitle;

  /// No description provided for @pauseBreatheIn.
  ///
  /// In en, this message translates to:
  /// **'Breathe in'**
  String get pauseBreatheIn;

  /// No description provided for @pauseBreatheOut.
  ///
  /// In en, this message translates to:
  /// **'Breathe out'**
  String get pauseBreatheOut;

  /// No description provided for @pauseTapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get pauseTapToStart;

  /// No description provided for @pauseSenseSee.
  ///
  /// In en, this message translates to:
  /// **'5 things you can see'**
  String get pauseSenseSee;

  /// No description provided for @pauseSenseTouch.
  ///
  /// In en, this message translates to:
  /// **'4 things you can touch'**
  String get pauseSenseTouch;

  /// No description provided for @pauseSenseHear.
  ///
  /// In en, this message translates to:
  /// **'3 things you can hear'**
  String get pauseSenseHear;

  /// No description provided for @pauseSenseSmell.
  ///
  /// In en, this message translates to:
  /// **'2 things you can smell'**
  String get pauseSenseSmell;

  /// No description provided for @pauseSenseTaste.
  ///
  /// In en, this message translates to:
  /// **'1 thing you can taste'**
  String get pauseSenseTaste;

  /// No description provided for @pauseGroundingTap.
  ///
  /// In en, this message translates to:
  /// **'Tap for each one you notice'**
  String get pauseGroundingTap;

  /// No description provided for @pauseBodyJaw.
  ///
  /// In en, this message translates to:
  /// **'Soften your jaw'**
  String get pauseBodyJaw;

  /// No description provided for @pauseBodyShoulders.
  ///
  /// In en, this message translates to:
  /// **'Let your shoulders drop'**
  String get pauseBodyShoulders;

  /// No description provided for @pauseBodyHands.
  ///
  /// In en, this message translates to:
  /// **'Unclench your hands'**
  String get pauseBodyHands;

  /// No description provided for @pauseBodyBelly.
  ///
  /// In en, this message translates to:
  /// **'Let your belly be soft'**
  String get pauseBodyBelly;

  /// No description provided for @pauseBodyFeet.
  ///
  /// In en, this message translates to:
  /// **'Feel your feet, heavy and warm'**
  String get pauseBodyFeet;

  /// No description provided for @pauseTapToSkip.
  ///
  /// In en, this message translates to:
  /// **'Tap to move on'**
  String get pauseTapToSkip;

  /// No description provided for @pauseDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get pauseDoneTitle;

  /// No description provided for @pauseDoneWeather.
  ///
  /// In en, this message translates to:
  /// **'How\'s the weather now?'**
  String get pauseDoneWeather;

  /// No description provided for @pauseAgain.
  ///
  /// In en, this message translates to:
  /// **'Another one'**
  String get pauseAgain;

  /// No description provided for @gratitudeMemoryTitle.
  ///
  /// In en, this message translates to:
  /// **'A good memory'**
  String get gratitudeMemoryTitle;

  /// No description provided for @gratitudeMemoryYearAgo.
  ///
  /// In en, this message translates to:
  /// **'A year ago today'**
  String get gratitudeMemoryYearAgo;

  /// No description provided for @gratitudeMemoryMonthAgo.
  ///
  /// In en, this message translates to:
  /// **'A month ago today'**
  String get gratitudeMemoryMonthAgo;

  /// No description provided for @gratitudeMemoryFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String gratitudeMemoryFrom(String date);

  /// No description provided for @habitFreshStart.
  ///
  /// In en, this message translates to:
  /// **'Fresh start'**
  String get habitFreshStart;

  /// No description provided for @habitRestDayHint.
  ///
  /// In en, this message translates to:
  /// **'One rest day a week won\'t break a streak.'**
  String get habitRestDayHint;

  /// No description provided for @intentionPickTomorrowTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a word for tomorrow'**
  String get intentionPickTomorrowTitle;

  /// No description provided for @windDownTitle.
  ///
  /// In en, this message translates to:
  /// **'Wind down'**
  String get windDownTitle;

  /// No description provided for @windDownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Three small steps to close the day'**
  String get windDownSubtitle;

  /// No description provided for @windDownIntro.
  ///
  /// In en, this message translates to:
  /// **'Let the day go, one step at a time.'**
  String get windDownIntro;

  /// No description provided for @windDownStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get windDownStart;

  /// No description provided for @windDownStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review today'**
  String get windDownStepReview;

  /// No description provided for @windDownStepReviewBody.
  ///
  /// In en, this message translates to:
  /// **'A few lines on how it went'**
  String get windDownStepReviewBody;

  /// No description provided for @windDownStepBreathe.
  ///
  /// In en, this message translates to:
  /// **'Breathe 4-7-8'**
  String get windDownStepBreathe;

  /// No description provided for @windDownStepBreatheBody.
  ///
  /// In en, this message translates to:
  /// **'Slows the body down for sleep'**
  String get windDownStepBreatheBody;

  /// No description provided for @windDownStepWord.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow\'s word'**
  String get windDownStepWord;

  /// No description provided for @windDownStepWordBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one to wake up to'**
  String get windDownStepWordBody;

  /// No description provided for @windDownStepWordSet.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow: {word}'**
  String windDownStepWordSet(String word);

  /// No description provided for @windDownDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep well.'**
  String get windDownDoneTitle;

  /// No description provided for @windDownDoneBody.
  ///
  /// In en, this message translates to:
  /// **'The day is done. You did enough.'**
  String get windDownDoneBody;

  /// No description provided for @aiHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI history'**
  String get aiHistoryTitle;

  /// No description provided for @aiHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'Every AI request on this device, retries included.'**
  String get aiHistoryNote;

  /// No description provided for @aiHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your AI requests will show here.'**
  String get aiHistoryEmpty;

  /// No description provided for @aiHistoryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get aiHistoryClear;

  /// No description provided for @aiHistoryClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear AI history?'**
  String get aiHistoryClearTitle;

  /// No description provided for @aiHistoryClearBody.
  ///
  /// In en, this message translates to:
  /// **'Only this list is cleared — saved scans and advice stay.'**
  String get aiHistoryClearBody;

  /// No description provided for @aiHistoryFoodScan.
  ///
  /// In en, this message translates to:
  /// **'Food scan'**
  String get aiHistoryFoodScan;

  /// No description provided for @aiHistoryMoneyAdvice.
  ///
  /// In en, this message translates to:
  /// **'Money advice'**
  String get aiHistoryMoneyAdvice;

  /// No description provided for @aiHistoryReflection.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get aiHistoryReflection;

  /// No description provided for @aiHistoryPrompts.
  ///
  /// In en, this message translates to:
  /// **'Journal prompts'**
  String get aiHistoryPrompts;

  /// No description provided for @aiHistorySuccess.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aiHistorySuccess;

  /// No description provided for @aiHistoryNoResult.
  ///
  /// In en, this message translates to:
  /// **'No result'**
  String get aiHistoryNoResult;

  /// No description provided for @aiHistoryFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get aiHistoryFailed;

  /// No description provided for @aiHistoryTimeout.
  ///
  /// In en, this message translates to:
  /// **'Timed out'**
  String get aiHistoryTimeout;

  /// No description provided for @aiHistoryOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get aiHistoryOffline;

  /// No description provided for @aiHistoryBusy.
  ///
  /// In en, this message translates to:
  /// **'AI busy'**
  String get aiHistoryBusy;

  /// No description provided for @aiHistoryApiError.
  ///
  /// In en, this message translates to:
  /// **'AI error'**
  String get aiHistoryApiError;

  /// No description provided for @aiHistoryKcal.
  ///
  /// In en, this message translates to:
  /// **'{name} · {kcal} kcal'**
  String aiHistoryKcal(String name, int kcal);

  /// No description provided for @aiHistorySeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String aiHistorySeconds(String seconds);

  /// No description provided for @aiHistoryTokens.
  ///
  /// In en, this message translates to:
  /// **'{prompt} → {reply} tokens'**
  String aiHistoryTokens(int prompt, int reply);

  /// No description provided for @recapWeatherHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'check-ins with yourself'**
  String get recapWeatherHeroLabel;

  /// No description provided for @recapStatMostCommonWeather.
  ///
  /// In en, this message translates to:
  /// **'Most often'**
  String get recapStatMostCommonWeather;

  /// No description provided for @recapStatDaysCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'Days checked in'**
  String get recapStatDaysCheckedIn;

  /// No description provided for @recapStatBrightDays.
  ///
  /// In en, this message translates to:
  /// **'Bright days'**
  String get recapStatBrightDays;

  /// No description provided for @recapWeatherInsight.
  ///
  /// In en, this message translates to:
  /// **'On days you did {routine}, your inner weather was brighter.'**
  String recapWeatherInsight(String routine);

  /// No description provided for @recapWeatherGreat.
  ///
  /// In en, this message translates to:
  /// **'You checked in with yourself almost every day. That\'s the practice.'**
  String get recapWeatherGreat;

  /// No description provided for @recapWeatherGood.
  ///
  /// In en, this message translates to:
  /// **'You kept noticing how you feel. Keep it going.'**
  String get recapWeatherGood;

  /// No description provided for @recapWeatherStarting.
  ///
  /// In en, this message translates to:
  /// **'A few check-ins already — every one counts.'**
  String get recapWeatherStarting;

  /// No description provided for @recapWeatherEmpty.
  ///
  /// In en, this message translates to:
  /// **'Try a two-second check-in: how\'s the weather inside?'**
  String get recapWeatherEmpty;

  /// No description provided for @moneyNeedHeading.
  ///
  /// In en, this message translates to:
  /// **'Need or want? (optional)'**
  String get moneyNeedHeading;

  /// No description provided for @moneyNeedNeed.
  ///
  /// In en, this message translates to:
  /// **'Need'**
  String get moneyNeedNeed;

  /// No description provided for @moneyNeedWant.
  ///
  /// In en, this message translates to:
  /// **'Want'**
  String get moneyNeedWant;

  /// No description provided for @moneyNeedImpulse.
  ///
  /// In en, this message translates to:
  /// **'Impulse'**
  String get moneyNeedImpulse;

  /// No description provided for @moneyFeelingHeading.
  ///
  /// In en, this message translates to:
  /// **'How did you feel? (optional)'**
  String get moneyFeelingHeading;

  /// No description provided for @moneyMindfulTitle.
  ///
  /// In en, this message translates to:
  /// **'Mindful spending'**
  String get moneyMindfulTitle;

  /// No description provided for @moneyMindfulImpulseWeather.
  ///
  /// In en, this message translates to:
  /// **'Impulse buys came most on {weather} days.'**
  String moneyMindfulImpulseWeather(String weather);

  /// No description provided for @aiHungerHeading.
  ///
  /// In en, this message translates to:
  /// **'How hungry were you? (optional)'**
  String get aiHungerHeading;

  /// No description provided for @aiHungerStarving.
  ///
  /// In en, this message translates to:
  /// **'Starving'**
  String get aiHungerStarving;

  /// No description provided for @aiHungerHungry.
  ///
  /// In en, this message translates to:
  /// **'Hungry'**
  String get aiHungerHungry;

  /// No description provided for @aiHungerPeckish.
  ///
  /// In en, this message translates to:
  /// **'Peckish'**
  String get aiHungerPeckish;

  /// No description provided for @aiHungerNotHungry.
  ///
  /// In en, this message translates to:
  /// **'Not really'**
  String get aiHungerNotHungry;

  /// No description provided for @aiScanSavedNotHungry.
  ///
  /// In en, this message translates to:
  /// **'Saved. Eating without hunger? A 1-minute pause can help next time.'**
  String get aiScanSavedNotHungry;

  /// No description provided for @weeklyReflectionPrompt.
  ///
  /// In en, this message translates to:
  /// **'You are a warm, gentle journaling companion. Below is one week of someone\'s journal entries, mood check-ins (as inner weather), words of the day, routines and breathing.\n\n{data}\n\nWrite a short, kind reflection on their week. Notice patterns and good moments. Never judge, diagnose or give medical advice, and never scold about missed routines or heavy weather — feelings are not good or bad. Speak to them as \"you\". Don\'t quote the data back word for word.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly these keys:\n\"summary\": a string of two or three sentences on how the week went,\n\"highlights\": an array of 2 to 3 short strings, each a good moment or pattern worth noticing,\n\"suggestion\": a string with one small, gentle thing to try next week,\n\"question\": a string with one open question to reflect on.'**
  String weeklyReflectionPrompt(String data);

  /// No description provided for @journalPromptsPrompt.
  ///
  /// In en, this message translates to:
  /// **'You suggest journal prompts. Here is what\'s known about the person right now:\n\n{data}\n\nSuggest 3 short, open, kind journal prompts that fit the entry type and how they seem to feel — one sentence each, under 12 words. No advice, no judgment, no questions about health.\nReply in English.\nRespond with a single JSON object only — no markdown, no explanation, no code blocks — with exactly one key:\n\"prompts\": an array of 3 strings.'**
  String journalPromptsPrompt(String data);

  /// No description provided for @reflectWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Reflect on my week'**
  String get reflectWeekTitle;

  /// No description provided for @reflectWeekSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI reads this week\'s journal and check-ins — only when you tap'**
  String get reflectWeekSubtitle;

  /// No description provided for @reflectWeekAction.
  ///
  /// In en, this message translates to:
  /// **'Reflect'**
  String get reflectWeekAction;

  /// No description provided for @reflectWeekLoading.
  ///
  /// In en, this message translates to:
  /// **'Reflecting on your week…'**
  String get reflectWeekLoading;

  /// No description provided for @reflectWeekInProgress.
  ///
  /// In en, this message translates to:
  /// **'Still reflecting on your week…'**
  String get reflectWeekInProgress;

  /// No description provided for @reflectWeekEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a journal entry or check in first — then there\'s a week to reflect on.'**
  String get reflectWeekEmpty;

  /// No description provided for @reflectWeekReady.
  ///
  /// In en, this message translates to:
  /// **'Your week\'s reflection is ready — tap to view'**
  String get reflectWeekReady;

  /// No description provided for @reflectSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get reflectSheetTitle;

  /// No description provided for @reflectHighlights.
  ///
  /// In en, this message translates to:
  /// **'Good moments'**
  String get reflectHighlights;

  /// No description provided for @reflectSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Something gentle to try'**
  String get reflectSuggestion;

  /// No description provided for @reflectQuestion.
  ///
  /// In en, this message translates to:
  /// **'A question to sit with'**
  String get reflectQuestion;

  /// No description provided for @reflectDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AI reflections can be off. Kept only in this device\'s AI history.'**
  String get reflectDisclaimer;

  /// No description provided for @notifReflectionProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get notifReflectionProgressTitle;

  /// No description provided for @notifReflectionFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reflect on your week'**
  String get notifReflectionFailedTitle;

  /// No description provided for @notifReflectionProgressChannelName.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection progress'**
  String get notifReflectionProgressChannelName;

  /// No description provided for @notifReflectionProgressChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Shows while your weekly reflection is being written'**
  String get notifReflectionProgressChannelDescription;

  /// No description provided for @notifReflectionResultChannelName.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection results'**
  String get notifReflectionResultChannelName;

  /// No description provided for @notifReflectionResultChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'When a weekly reflection couldn\'t be written'**
  String get notifReflectionResultChannelDescription;

  /// No description provided for @journalSuggestPrompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest a prompt'**
  String get journalSuggestPrompt;

  /// No description provided for @journalSuggestingPrompts.
  ///
  /// In en, this message translates to:
  /// **'Thinking of prompts…'**
  String get journalSuggestingPrompts;

  /// No description provided for @journalPromptsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get prompts: {message}'**
  String journalPromptsFailed(String message);

  /// No description provided for @aiFeaturesTitle.
  ///
  /// In en, this message translates to:
  /// **'AI features'**
  String get aiFeaturesTitle;

  /// No description provided for @aiFeatureAdviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Where this month\'s money goes, and how to save'**
  String get aiFeatureAdviceSubtitle;

  /// No description provided for @aiFeatureAdviceAction.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aiFeatureAdviceAction;

  /// No description provided for @aiFeaturePromptsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ideas to get you writing, in the journal sheet'**
  String get aiFeaturePromptsSubtitle;

  /// No description provided for @aiFeaturePromptsAction.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get aiFeaturePromptsAction;

  /// No description provided for @aiFeatureScanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Snap a meal for a nutrition estimate'**
  String get aiFeatureScanSubtitle;

  /// No description provided for @aiFeatureScanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get aiFeatureScanAction;

  /// No description provided for @pauseVoiceMute.
  ///
  /// In en, this message translates to:
  /// **'Mute voice'**
  String get pauseVoiceMute;

  /// No description provided for @pauseVoiceUnmute.
  ///
  /// In en, this message translates to:
  /// **'Turn voice on'**
  String get pauseVoiceUnmute;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

# Mindful App

Personal productivity app: journaling, routines (habits), tasks, money,
guided breathing, mood check-ins and mindful pauses, AI food scans and a
monthly recap. Glass dark theme
(liquid glass by default, frosted optional). Google Sign-In → Supabase.
Runs on iOS, Android, macOS and the web.

Contents: 1 Stack · 2 Data · 3 Auth · 4 Theme & glass · 5 Navigation &
layout · 6 Features · 7 Platform integrations · 8 Web · 9 Localization ·
10 UI conventions · 11 Setup & assets · 12 Non-goals

---

## 1. Stack (do not deviate)

| Concern | Choice |
|---|---|
| State | Riverpod (hand-written providers — see Code generation) |
| Navigation | go_router, named routes |
| Auth | google_sign_in + supabase_flutter |
| Backend | Supabase (database + `photos` storage bucket) — no custom backend, no Firebase |
| Backup | googleapis Drive (backup/restore only) |
| Local cache | hive_ce (hive 2.x API/format; hive 2.x throws under WebAssembly) |
| Secure storage | flutter_secure_storage |
| Models | Freezed + json_serializable |
| Notifications | flutter_local_notifications |
| Images | image_picker, cached_network_image, flutter_image_compress |
| QR | qr_flutter (show) + mobile_scanner (scan) |
| Localization | flutter_localizations + gen-l10n (en, id) |
| Misc | intl, flutter_dotenv, home_widget, quick_actions, audioplayers, wakelock_plus |
| Liquid glass | liquid_glass_widgets (≥ 1.17.4), imported `as lg` everywhere (names clash with the app's) |
| AI | google_generative_ai, via the `gemini-proxy` Edge Function |
| Animations | Flutter built-in only (exception: springs inside liquid_glass_widgets) |

### Code generation
build_runner (riverpod_generator / freezed / json_serializable) is limited by
build.yaml `generate_for` to data, domain, `*_controller.dart`,
`*_providers.dart`, shared services/models (+ habit_tab.dart, task_tab.dart,
unsynced_banner.dart).

riverpod_generator 2.x pins analyzer 7, which crashes on the newer Dart
syntax (dot shorthands) in the current SDK and liquid_glass_widgets. So:
- build_runner can't run on the current SDK — **new providers are
  hand-written** (existing `.g.dart` files stay as they are).
- Generated code never goes in a widget file, and generated files never
  import Flutter/glass widgets.
- Lifts once Riverpod moves to 3.x.

### Platform checks
Never `dart:io` `Platform` (throws on web). Use
core/platform/platform_features.dart: `isPhonePlatform`, `isNativeIOS`,
`isNativeAndroid`, `isWebPlatform`. `defaultTargetPlatform` alone isn't
enough for plugins (Safari on iPhone reports iOS); layout may follow it.
Phone-only plugins (home_widget, quick_actions, camera) are skipped off
phones via `isPhonePlatform`.

---

## 2. Data

Schema + RLS + partner functions + migrations: **supabase/schema.sql**.
Every table has RLS `auth.uid() = user_id`.

### Storage model
- **Supabase** is primary. Photos in Storage bucket `photos` (private).
- **Hive** cache: optimistic writes — Hive first, Supabase async. Sync on
  open, skipped if the last sync was < 5 min ago.
- **Offline**: a failed write is stored with `syncStatus = pending` and
  retried on next open or when connectivity returns. If anything has been
  pending > 24h, Home shows "Some data hasn't synced. Tap to retry." →
  `SyncService.retryPending()`.
- Offline-first is best-effort, not guaranteed. No conflict resolution
  beyond skip-existing on Drive restore.
- Nullable columns added after launch (`habits.tags`, `habit_logs.tags`,
  `money_entries.budget_period`) are left out of upserts while null
  (`includeIfNull: false`), so an app update works against a database not
  yet migrated. Writes that must send a possibly-missing column retry
  without it on PGRST204.

### One list provider per feature
Every screen showing a feature's data watches that feature's list provider,
and every write goes through (or invalidates) it — so Home, the tab, the
detail view and the home-screen widgets update together:
- tasks: `TaskTabController.save / complete / delete` (reloads list +
  `taskByIdProvider(id)` + widgets). Sheets never write to TaskRepository
  directly.
- routines: `HabitTabController` (log / unlog / archive / restore / delete),
  or `ref.invalidate(habitTabControllerProvider)` after a save.
  `habitByIdProvider` and `archivedHabitsProvider` derive from it.
- money: invalidate `moneyEntriesProvider` (whole family) +
  `remainingBudgetProvider`; budget saves also invalidate the budget +
  `budgetCurrency` providers.
- journal: `JournalEntries` controller (create / update / delete).

### Drive backup (optional)
Monthly auto + on-demand from Settings. JSON export to
`/AppFolder/backups/YYYY-MM/`. Restore is explicit opt-in with a
skip-existing rule. Device preferences (background, glass style, breathing
prefs, mindful bell), breathing sessions, mood check-ins and daily
intentions are not backed up.

---

## 3. Auth

- Google Sign-In → ID token → `supabase.auth.signInWithIdToken`. Only the
  Supabase session is kept. Drive OAuth only from Settings, never at login.
- Web: Supabase's Google redirect instead (see Web).
- Splash: no onboarding flag → `/onboarding`; valid session →
  `/home/today`; else `/login`.
- **Sign-out** (`AuthNotifier.signOut`) drops everything account-owned so
  the next account starts clean:
  - task/habit reminders cancelled and ids freed
    (`NotificationService.forgetAllItemReminders`)
  - every box in `AuthNotifier.userDataBoxNames` cleared (journal, habits,
    habit logs, tasks, money entries, budget settings, money partner +
    partner entries, breathing sessions, mood check-ins, daily
    intentions, AI request log, spending moods) — **add every new account
    box
    there**
  - SyncService recreated (so its throttle can't skip the next account's
    first sync); home/lock widgets redrawn empty
  - unsynced writes are dropped; device preferences (language, background,
    glass style, breathing sounds, journal reminder toggles, mindful bell)
    are kept.

---

## 4. Theme & glass

### Colors (GlassTheme — core/theme/glass_theme.dart, a ThemeExtension)
Background `0xFF121312` near-black (navy `0A1628` survives only as the
icon color on tinted write buttons). All colors and text styles come from the
theme — no inline styles.

| Token | Value | Use |
|---|---|---|
| cardColor / cardBorder | white 6% / 12% | flat surfaces matching cards (dividers, chips) |
| strongCardColor / strongCardBorder | white 8% / 15% | |
| textPrimary / Secondary / Muted / Hint | white / 65% / 54% / 48% | all pass WCAG 4.5:1 at 12px on the background and cards (text_contrast_test) |
| homeAccent | `0xFFFFFFFF` | Home tab |
| taskAccent | `0xFF60A5FA` blue | Tasks & Routines tab, tasks |
| habitAccent | `0xFFA78BFA` purple | routines (fallback for routine color) |
| journalAccent | `0xFFFCD34D` yellow | Mindfulness tab, journal |
| exerciseAccent | `0xFFF9A8D4` pink | breathing |
| moneyAccent | `0xFF34D399` green | Money tab, income |
| moneySpending | `0xFFFC8181` red | spending |
| aiAccent | `0xFF818CF8` indigo | AI tab |
| writeAccent | `0xFF14E6AA` teal | write button on Home, global success |
| accentTeal / Purple / Amber / Blue | `14E6AA` / `7C6AF7` / `F7C46A` / `6BB8F0` | legacy, non-feature use |

A feature's accent tints its nav icon + glow, the nav droplet, the write
button, pills, progress bars, checkbox fills and highlights. A card of
PromptRows uses one pill color (`PromptRowAccent` — e.g. journalAccent on
Home's Mindfulness card); the icon tiles keep their own colors. Section
headers are white, their link ("view all", "History") textSecondary with
a chevron.

### BlobBackground (shared/widgets/blob_background.dart)
Used by every main screen. Stack, bottom → top:
1. optional custom photo (`Image.file`, cover, decoded at ~screen size) +
   scrim (background color at 55%, `customBackgroundScrimOpacity`)
2. three blobs (IgnorePointer + RepaintBoundary): teal `14E6AA` 200px 18%
   top-right, blue `378ADD` 160px 18% bottom-left, purple `7C6AF7` 120px
   12% mid-right. The blur is baked into a RadialGradient, **not** a live
   `ImageFilter.blur` (Impeller has no raster cache; σ60 blurs re-ran every
   frame).
3. content, inside a backdrop group matching the glass style
   (`lg.GlassBackdropGroup` / Flutter `BackdropGroup`) so all glass on a
   screen shares one backdrop read. Content is capped at 720 wide
   (`maxContentWidth`; 1200 for list/detail tabs).

### Custom background (Settings → Background)
- `CustomBackgroundRepository`: copies the pick to
  `<documents>/backgrounds/bg_<timestamp>.<ext>` (deleting the old one) and
  stores only the **file name** in secure storage `custom_background_file`
  (the iOS container path changes across updates). New name per pick so the
  image cache never serves the old one. Web: a data: URI in Hive box
  `custom_background`.
- `CustomBackgroundController` (keepAlive): absolute path,
  `pickFromGallery()` (max 2160px, quality 88; false on cancel), `reset()`.
- app.dart provides it via `AppBackgroundScope` (InheritedWidget, so
  BlobBackground works without ProviderScope in tests). Missing file → the
  default background, silently. Device-local.

### Glass style — liquid | frosted
`GlassStyle` (core/theme/glass_style.dart, pure Dart). Every glass widget
reads `GlassStyleScope.of(context)` (InheritedWidget; no scope = liquid)
and draws itself in that style — no widget decides its own look.
- **liquid** (default on native): liquid_glass_widgets shaders + springs,
  platform tab bar positions, minimize-on-scroll, write-menu morph.
- **frosted** (default on web — shaders are heavy in a browser): BackdropFilter
  blur + translucent fill + hairline border; the bottom island nav with the
  radial-arc write button. Lighter on older GPUs.

Persisted in secure storage `glass_style` via SettingsRepository (unset →
`GlassStyleController.defaultStyle`; unknown → liquid). The controller's
`restore()` runs in `main()` before `runApp` (no frame in the wrong style);
`select()` persists and restyles instantly. Settings row:
`GlassStyleSection`. Native home/lock widgets are unaffected.

### Liquid glass setup
- main.dart: `lg.LiquidGlassWidgets.initialize()` (loads shaders; only in
  liquid style — frosted loads them on switch), then `runApp` wrapped in
  `lg.LiquidGlassWidgets.wrap(brightnessResolver: Theme.maybeBrightnessOf,
  adaptiveQuality: true, theme: GlassThemeData.classic())` — presets were
  tuned on the classic look, not the package's iOS 27 default.
- MaterialApp.builder, outermost → in: GlassStyleScope → AppBackgroundScope
  → `lg.GlassNavigationShell` (iPhone Duo strip) → `Material(transparency)`
  (glass menus portal to the root overlay and need a Material ancestor) →
  AiActivityOverlay → router.
- Package handles accessibility: Reduce Motion snaps springs, Increase
  Contrast swaps in a frosted panel.
- `MaterialApp.scrollBehavior = GlassScrollBehavior` — glow overscroll, not
  the M3 stretch (its filtered Transform made backdrop glass see-through).

Materials (core/theme/liquid_glass_presets.dart):

| Preset | Body / thickness / blur | Used by |
|---|---|---|
| card | white 6% / 16 / 14 | GlassCard |
| strongCard | white 9% / 22 / 18 | strong GlassCard, sheets, dialogs, ExperimentalBanner |
| chrome | white 8% / 28 / 8 | tab bar, GlassIconButton, LoginLanguageButton |
| tinted(c) | c at 80%, else chrome | write button |

Cards blur more and refract less (readable text); chrome is thicker and
clearer (visibly bends content under it).

### Shared glass widgets (shared/widgets/)
- **GlassCard** (`child, strong, borderRadius, padding, margin`). Liquid:
  `lg.GlassContainer.card` with a superellipse, standard (single-pass,
  list-safe) quality; nested glass controls render flat by design. Frosted:
  0.5px border → ClipRRect → `BackdropFilter.grouped` blur 20 (strong 24) →
  fill. Used for all content cards.
- **GlassIconButton** (`icon, onTap, size 38, iconSize 18, iconColor
  white60, tooltip` = semantics label). Liquid `lg.GlassButton` chrome
  circle; frosted blurred 8% circle.
- **TintedPill** (`label, color, onTap?, icon?`): 13px w600, radius 20.
  Liquid: gradient color 22% + white sheen → color 16%, 0.5px border at
  30%; press scales to 0.94 then elastic spring back. Frosted: flat 18%
  fill, 25% border, no press animation. No `onTap` → no gestures (taps
  reach the row). Given a tight width, label + icon center (full-width
  primary actions).
- Also: GlassPageScaffold (full pages outside the shell), IntroCard (empty
  states), SectionHeader, MonthCalendarHeader/Grid, ShakeWidget,
  UnsyncedBadge, PickedImage, DeferredScreen, showGlassBottomSheet.

---

## 5. Navigation & layout

### Routes (go_router)
```
/splash /onboarding /login
/home                         shell, 5 tabs:
  /home/today                 HomeTab (default)
  /home/tasks                 PlanTab — tasks + routines
  /home/journal               JournalTab — "Mindfulness": journal + breathing
  /home/money                 MoneyTab
  /home/ai                    AITab
/journal/history              JournalHistoryScreen
/journal/:id/edit             JournalEditorScreen (edit only)
/habits/:id                   HabitDetailScreen
/settings                     SettingsScreen
/recap/:month                 MonthlyRecapScreen (month = yyyy-MM)
/exercise/activity            ExerciseActivityScreen
/exercise/breathing/:exercise BreathingSessionScreen (unknown → equal)
/pause                        PauseScreen (1-minute reset)
/wind-down                    WindDownScreen (evening flow)
```
- Redirects: unauthenticated → /login (except /onboarding); authenticated
  on /login or /splash → /home/today; `/home/exercise` → `/home/journal`.
- Removed (now sheets or merged): /journal/new, /journal/:id, /habits/new,
  /habits/:id/edit, /tasks/*, /home/habits.
- Deferred imports (smaller web JS): Settings, monthly recap, breathing
  session, exercise activity — loaded via `DeferredScreen`. Nothing may
  import them eagerly; open the recap with `openMonthlyRecap`.

### Tab bar
5 icon-only tabs (label = semantics label), icon 22, inactive white 50% (`NavBarMetrics.inactiveIconColor`),
active = tab accent + glow. Defined in nav_tabs.dart:

| # | Tab | Icon | Accent |
|---|---|---|---|
| 0 | Home | home_outlined | homeAccent |
| 1 | Tasks & Routines | checklist_outlined | taskAccent |
| 2 | Mindfulness | menu_book_outlined | journalAccent |
| 3 | Money | account_balance_wallet_outlined | moneyAccent |
| 4 | AI | auto_awesome_outlined | aiAccent |

No settings/profile tab — Settings is the gear on Home. Every tab pads its
bottom ≥ 88px to clear the nav.

**Liquid**: `lg.GlassTabBar`, chrome glass, height 56. The selection is a
liquid droplet tinted 16% with the tab accent; jelly slide between tabs,
drag to scrub. Placement (`resolveNavPlacement`, nav_placement.dart, pure):

| Placement | Where | Widget |
|---|---|---|
| bottom | phones (any orientation), iPad Split View < 600 shortest side, desktop windows < 640 wide | FloatingNavBar — tab bar + 10 + WriteButton(56), centered max 520, padding 14/12. iPhone only: minimizes on scroll down to the selected tab (46) |
| rail | Android tablets/unfolded foldables (shortest ≥ 600), Mac/Windows/Linux (or desktop browser) ≥ 640 wide | RailNavBar — 84 wide leading `lg.GlassVerticalBar`; write button top, capsule centered |
| top | iPad at regular width (no hinge) | TopNavBar — tabs centered (64 each), write button trailing; content pushed down 72 |
| verticalStrip | iPhone Duo's system bar strip | StripNavBar — vertical capsule, WriteButton(48) on top |

A hinge: iPad-sized windows keep the bottom bar on the right screen;
Android gets the rail on the left screen's outer edge. HomeScreen keeps the
same widget tree around the shell in every placement, so resizing keeps
tab state.

**Frosted** (FrostedNavBar / FrostedWriteButton): never minimizes. Bottom
island (white 9%, 0.5px white 18% border, radius 28, blur 24, items with an
accent underline dot) + 52px gradient write button — everywhere except the
rail placement, which gets FrostedRailNavBar (island stood on end).

### Write button
Liquid `lg.GlassButton`, tinted glass (80% of the accent), superellipse,
`Icons.edit_outlined` in navy. Tint = writeAccent on Home/no tab, else the
tab accent (`writeButtonGradient(...).first`), eased over 250ms.
- Tap: the menu morphs out of the button (`lg.GlassMenu`).
- Long press: menu opens under the finger; slide onto an item (selection
  haptic) and lift to open it; lifting elsewhere leaves it open.
- Frosted: tap → glass bottom sheet; long press → radial arc (slots left,
  up-left, up-right, right in menu order), drag + release to open.
- Home widget pencil (`mindful://open-write-sheet`) → the same items as a
  bottom sheet (`showWriteOptionsSheet`).

Items (`writeOptionsFor`, write_options_sheet.dart):
- Home / AI / no tab: Build new routine, Do new task, Write journal, Record
  spending
- Tasks & Routines: Build new routine, Do new task
- Mindfulness: Write today's plan / Review today / Gratitude journal /
  Check in
- Money: Add spending / Add income

### Big screens & two-pane
- `AppLayout` (core/constants/layout.dart). Phone layout centered rather
  than stretched. From 720 wide, `showGlassBottomSheet` shows a centered
  560 GlassDialog (still a route — pop-with-result works). macOS min window
  380×640.
- **Two-pane** (`AppLayout.isTwoPane`): width ≥ 640 AND (shortest side ≥
  600 OR landscape). `SplitTabLayout` (split_tab_layout.dart) is the one
  two-column rule — each column scrolls on its own; only `navScrollFrom`
  drives the tab-bar minimize. Every tab splits the same way so columns
  never jump between tabs: 3 : 2, 20 gap, padding 20/20/20/88
  (`tabPadding`), and the tab's title (`TabTitle`, 40 tall with or without
  buttons; Home: the greeting + gear) spans both columns, 16 above them.
  Phones keep the title at the top of the scrolling column.
- **ListDetailLayout** (Home + Tasks & Routines): list ~3/5 + DetailPane
  ~2/5. Rows call `openTaskDetail` / `openRoutineDetail`: inside a
  `DetailSelectionScope` (pane mode) they select into the pane
  (TaskDetailView / HabitDetailView); elsewhere they open the sheet / push
  /habits/:id. Selected row tinted 12% (Home: name in that color). Hint
  "Pick a task or routine…" when nothing is selected. TaskDetailView never
  closes itself — it reports `onFollowUp / onCompleted / onDeleted`, and
  TaskDetailSheet pops on each. Selection is per-tab state, survives tab
  switches/resizes/rotation, not in the URL.
- **Foldables** (`AppLayout.verticalSeparator`): a hinge or a book-style
  half-open vertical fold → always two-pane, split at the separator.
  Flat-unfolded, tabletop or closed → normal screen of that size.
  Single-column screens sit on the left screen; nav on the right.

---

## 6. Features

### Common sheet rules
- Every add/detail is a bottom sheet (`showModalBottomSheet`,
  isScrollControlled, transparent background, top radius 28, strong
  GlassCard, 40×4 white30 drag handle). Full-page exceptions: habit
  calendar, journal editor/history, recap, breathing session, exercise
  activity.
- Autofocus the first field. Empty required field → `ShakeWidget`.
- Primary action at the bottom (never in an AppBar). Destructive actions in
  a nested sheet or AlertDialog. `"⋯"` opens Edit / Delete.

### Onboarding (first launch)
Flag in secure storage. 4 slides on deep blue with CustomPainter morphs:
growth chart → open book with pen → calendar with dots → checklist. Each
slide has a looping idle painter (paused during transitions); transitions
are `*_to_*_painter.dart` driven by `progress` 0→1.
- `OnboardingController` (ChangeNotifier): transition controller 600ms
  easeInOutCubic, idle 2400ms repeat-reverse, `goNext/goBack`,
  `indicatorValue(i)` for the mid-swipe indicator (4 icons, active 1.4x +
  writeAccent dot).
- CTA "Next", last slide "Let's go! →" triggers Google sign-in directly:
  success → `setOnboardingSeen()` → /home/today; fail → SnackBar
  "Sign-in cancelled. Try again."
- `disableAnimations` → no animations.

### Login
BlobBackground. Top-right `LoginLanguageButton` (glass pill, language name
→ the shared `pickAppLanguage` sheet). Title + tagline, then
`LoginFeatureCarousel`: one slide per feature in its accent (journal,
tasks & routines, money, breathing, AI food check, monthly recap) — flat
outlined icon on a breathing badge with an orbiting-dots ring; parallax
mid-swipe; dot indicator; auto-advances every 4s, paused while dragging
(none with `disableAnimations`). Bottom: full-width TintedPill "Sign in
with Google" (writeAccent) with a spinner while signing in.

### Home (/home/today)
CustomScrollView in BlobBackground. Top → bottom:
1. **Header** (not a card): date (13px), "Good morning, <firstName>"
   (26px bold), Today's word pill, QuoteWidget; Settings gear GlassIconButton top-right →
   /settings.
2. **Unsynced banner** (pending > 24h) and **monthly recap banner**.
3. **Remaining budget card** — only when a budget is set: one
   BudgetProgressTile (daily budget, else the shortest set) + "view all ›"
   → /home/money; "Add spending" / "Add income" pills.
4. **Be mindful** (BeMindfulSection) — a feature tour for new users: short
   intro + a card with the next 2 steps not yet tried. Order:
   build a routine → record spending → add a task → scan food → breathe →
   write a journal → set a budget. "Tried" is read from the data (any
   routine / spending / task / scan / session / entry / budget > 0) —
   nothing persisted. A loading step holds back later ones; a failed one is
   skipped. Hidden entirely when all are done. Pure logic:
   home/domain/be_mindful_steps.dart.
5. **Today's Todo** (TodayTodoCard): header + "view all" → /home/tasks. One
   card: up to 3 incomplete tasks due today/overdue (TodayTaskRow → task
   detail), divider, today's unlogged routines (TodayRoutineRow — icon in
   the routine's color, RoutinePill actions; tapping a pill logs it and the
   row leaves). Done items never show on Home. Empty → dashed "What needs
   to be done today?"; all done → "All done!". Pills "Add todo" / "Add
   routine". Tasks and routines load independently.
6. **Mindfulness** card (MindfulnessSection): Inner weather row (see
   Mindful moments), "Write today's plan" (→ journal plan), "Review
   today" (→ journal review), "Breathing exercise" (→
   BreathingPickerSheet → session), "1-minute pause" (→ /pause). Header
   "view all" → /home/journal. Below it, GratitudeMemoryCard (see
   Mindfulness).

**Quotes**: assets/quotes.json (`{ "quotes": [{ "quote", "author" }] }`).
`QuoteService.dailyQuote()` = index `dayOfYear % length` (changes at
midnight). Shown italic 13px, 2 lines max, "— Author" below; tap → full
quote in a sheet.

### Tasks & Routines (/home/tasks — PlanTab)
Title only (adding via the write button or empty-state IntroCards). One
CustomScrollView (PlanList); each half is its own Consumer and loads on
its own.

**Routines** (first — they repeat daily; RoutineSection):
- Card of today's active routines: icon, name, action pills (RoutinePill;
  logged one tinted in `routineColorOf`; more than 2 wrap under the name —
  `RoutineRowLayout`, also on Home). Tapping the selected action (or
  "Done") undoes today's log. Tap row → detail; long press → Edit /
  Archive / Delete.
- "Archived (N)" → ArchivedHabitsSheet (Restore / delete). Archive hides
  it from lists/widgets/recap and cancels its reminder; history kept.
- **Delete** removes the habit's logs first, then the habit
  (`habit_logs.habit_id` has no cascade) — Supabase first, then Hive, so a
  failure changes nothing (SnackBar).
- Empty: IntroCard "Routines repeat every day" + "Add routine".

**Tasks** (TaskSections): groups Today / Upcoming / No date / Completed
(collapsed) — pure `groupTasks` memoized by `taskGroupsProvider`; one card
per group, built lazily. Row: checkbox (taskAccent) + name + due chip. Tap
→ detail; long press → Edit / Convert to routine / Delete. Empty: IntroCard
"Clear your head, one task at a time" + "Add task"; every task done → a
"Todo" header + "All caught up…" row with "Add task" above Completed.
Due chip: taskAccent, red when overdue, muted on completed tasks (no
overdue, no reminder bell).

**Convert task → routine**: opens AddHabitSheet(fromTask) — title "Convert
to routine", pre-fills name and (if the task had a reminder) that time on
Mon–Fri; due date and subtasks are dropped. On save: habit + reminder
saved, **then** the task deleted (`forgetTaskReminder` + delete). Closing
without saving keeps the task.

**HabitDetailScreen** (/habits/:id, GlassPageScaffold): month calendar
(swipe months), streak. Habits with actions show the action label per day
and an "Actions this month" card (counts + bars); habits with tags also
show per-action tag counts and a "Tags this month" card (pure:
habits/domain/habit_action_summary.dart). Tap a day up to today →
HabitDayLogSheet: current state + note, "Change to" chips (Not done /
each action / Done), tag counters (0–99, while done), Save →
`HabitDetailController.setDayLog` (save or delete the log, refresh list +
widgets).

**Routine tags** (HabitTag): optional labels across all actions (e.g. Gym:
Push/Pull/Leg + Heavy/Easy). A log holds `{tagId: count}`. Referenced by id
(renames keep history; removed tags' counts kept but hidden). Logging from
Home/tab/widgets is untagged; tags are set from the day log sheet.
Switching a day's action keeps its tags and note.

**Sheets**
- AddTaskSheet "What to do": name, due date, reminder (only with a due
  date; default 9:00 that day), subtasks toggle + list, "Add task".
- AddHabitSheet "Build new habit" (edit: "Save changes"): name, icon grid
  (20 presets stored as emoji, drawn by HabitIcon), 7 color swatches,
  reminder days (Mon–Sun) + time, custom actions, tags.
- TaskDetailSheet: name, due, reminder, subtask checkboxes + progress bar,
  "Mark as done"; ⋯ → Edit / Convert / Delete.

### Mindfulness (/home/journal — JournalTab)
Journal + breathing on one tab. `JournalType`: review ("Today review",
default; unknown/null reads as review), plan, gratitude.

Phone layout:
- **Inner weather** (InnerWeatherSection): forecast + This week + "Check
  in" — see Mindful moments.
- **Today's journal** (JournalTodaySection): horizontal 132px strip of
  today's entries (JournalTodayCard: type badge, mood, 3 lines, time,
  unsynced dot → JournalDetailSheet) + a trailing "+ Write" card; "view
  all" → /journal/history. Empty → JournalPromptRows (plan / review).
- **A good memory** (GratitudeMemoryCard, also on Home): a past
  gratitude entry resurfaced — this day a year ago (any year), else a
  month ago, else a random one ≥ 7 days old, seeded by the date so it
  holds all day (pure: journal/domain/gratitude_memory.dart). Header,
  when ("A year ago today" / "From Mar 3, 2026"), 3 lines italic; tap →
  JournalDetailSheet. Hidden when there's none.
- **Breathing** (BreathingSection): header + "History" →
  /exercise/activity; card of the first 3 exercises + "Show all (N more)" /
  "Show less".

Two-pane: left = today's entries in a 2-column grid + prompt rows incl.
"Gratitude journal" + all exercises + ExerciseStatsRow; right = the
journal history inline (JournalHistoryView), which drives minimize.

**JournalHistoryScreen** (/journal/history): search field (title + body,
all months, hides the calendar), month calendar (can't page past this
month; days tinted journalAccent 30% +15% per extra entry, max 75%), then
entries grouped by day, newest first. Tap a day to filter, again to clear.
Pure logic: journal/domain/journal_grouping.dart.

**Sheets & editor**
- AddJournalSheet "What's going on": type chips (initialType), body (hint
  follows the type), mood row, photo button, "Save entry"; rides the
  keyboard.
- JournalDetailSheet: date, mood, type badge, title, body, photos (tap →
  full screen); ⋯ → Edit (/journal/:id/edit) / Delete.
- JournalEditorScreen (edit only): type selector, title, body (autofocus),
  photo strip; sticky mood row and action bar ("Save") above the keyboard
  (`resizeToAvoidBottomInset`).
- Moods: `moodIcon` (journal_labels.dart); selected scales 1.3x + accent
  dot, others at 40%.

### Mindful moments (inner weather · today's word · bell · pause)
Small, playful check-ins through the day — each takes seconds, none
scolds. Code: features/mindful/ (domain pure, data, presentation).

**Inner weather** (mood check-in) — "What's the weather inside?"
- `InnerWeather` (stored as its json name): sunny "Bright" (journalAccent),
  partlyCloudy "Mixed" (writeAccent), cloudy "Flat" (accentBlue), foggy
  "Tired" (textSecondary), rainy "Low" (aiAccent), stormy "Tense"
  (habitAccent). Icons: wb_sunny / wb_twilight / cloud / foggy /
  umbrella / thunderstorm (outlined). `weatherColor` / `weatherIcon`
  are the only maps.
- **CheckInSheet**: 3×2 grid of weather tiles. Picking one fills it with
  its color (22%), bounces the icon (1.0 → 1.15, elasticOut) and dims the
  rest to 45%; a reply line fades in ("Rain passes. Be gentle with
  yourself."). Rainy / foggy / stormy also show "Try a 1-minute pause",
  which saves, then opens /pause. Then optional "What's behind it?" chips
  (sleep, work, family, friends, health, food, money, me time — stored in
  English) and an optional one-line note. "Check in" pill in the weather's
  color; no weather picked → ShakeWidget.
- **Today's forecast**: today's check-ins left → right by time, each an
  icon in its color over "9:12" — like a weather app's hourly strip. Tap
  one → CheckInDetailSheet (weather, time, tags, note, Delete with
  AlertDialog). Trailing "+" chip checks in again.
- **This week** (Mindfulness tab only): Mon–Sun, each day's dominant
  weather (most frequent, ties → latest; pure `dominantWeather`), a faint
  dot for no check-in, today ringed.
- Data: `MoodCheckin` {id, userId, weather, tags, note?, checkedAt (UTC),
  createdAt, syncStatus}; table `mood_checkins`; Hive box `mood_checkins`
  (account box). Optimistic + upsert like breathing sessions; SyncService
  retries pending and refreshes. Providers: `moodCheckinsProvider` (all,
  newest first), `todayCheckinsProvider`, `weekWeatherProvider`; every
  write goes through `MoodCheckinsController` (save / delete).

**Today's word** (daily intention)
- One word or short phrase (≤ 24 chars) to carry through the day.
- **IntentionSheet** "Pick a word for today": the word shown big (32 bold,
  journalAccent), popping in (scale + fade, 250ms) on every change; a
  "Surprise me" dice button (casino_outlined) picks a random suggestion;
  suggestion chips (Patient, Present, Kind, Brave, Gentle, Focused,
  Curious, Grateful, Calm, Playful, Honest, Steady — localized, stored as
  shown); "Or your own" field; "Set word". Empty → ShakeWidget.
- **Evening** (from 17:00, word set, not reflected): "Did you live
  <word> today?" — Yes! / A little / Not today. Each pops with a reply
  ("Lovely.", "A little counts.", "Tomorrow's a new word.").
- **Home header pill** (under the greeting, above the quote), by
  `intentionPhase(intention, now)` (pure): none → "Pick a word for today"
  (outlined); set → "Today's word · Patient"; evening → "Did you live
  Patient today?"; reflected → "Patient" + the reflection icon. Tap opens
  the sheet in the matching mode.
- Data: `DailyIntention` {day (local yyyy-MM-dd), word, reflection?
  (lived | partly | notToday), updatedAt, syncStatus}; table
  `daily_intentions` (unique user_id + day, upsert on it); Hive box
  `daily_intentions` keyed by day (account box). Controller:
  `DailyIntentionController` (setWord / reflect), provider
  `todayIntentionProvider`.

**Mindful bell** (phones; hidden on web)
- Settings → Notifications: "Mindful bell" switch + "1 / 3 / 5 a day"
  chips; secure storage `mindful_bell` = 0 (off, default) / 1 / 3 / 5.
  Device preference — kept on sign-out.
- Times: between 09:00 and 20:00, the window split into N equal slots,
  one random minute in each (so bells are never bunched). Seeded by the
  date (`bellTimesFor(day, count)`, pure), so re-scheduling on every start
  never moves a bell. Scheduled 7 days ahead (ids 5000–5034), one-shot,
  inexact; reconciled on start + language change (`mindfulBellProvider`,
  read from router.dart). Not opening the app for a week lets the bell go
  quiet — fine.
- Each bell is one of 6 prompts, rotating by day + slot: "Pause. Take
  three slow breaths." / "What can you hear right now?" / "Unclench your
  jaw. Drop your shoulders." / "Feel your feet on the ground." / "Look up.
  Find one thing that's beautiful." / "How's the weather inside?". Payload
  `pause` → /pause; the weather prompt's `checkin` → CheckInSheet.
- Android channel `mindful_bell` (default importance).

**Pause** (/pause, deferred) — a 1-minute reset
Framed like a breathing session (SessionTopBar: back, title + subtitle,
voice on/off button; back from a practice returns to the list), all in
exerciseAccent. Three practices as PromptRows in one card (pills
"Breathe" / "Start" / "Start"). Each practice (`PracticeFrame`) waits:
tap the middle or the Start pill to begin; then the middle does the
practice's tap and the pill reads Finish (ends early → "Welcome back.").
- **Three breaths** (~30s): a soft disc grows for 4s ("Breathe in"),
  shrinks for 6s ("Breathe out"), × 3; three dots fill one per breath.
- **5-4-3-2-1** (~1 min): one sense at a time — "5 things you can see",
  4 touch, 3 hear, 2 smell, 1 taste. N empty dots; each tap anywhere fills
  one with a pop; when full, the next sense slides in. Segment bar on top.
- **Body check** (~40s): jaw → shoulders → hands → belly → feet, 8s each
  ("Soften your jaw"), a progress ring per step; tap to skip ahead.
Every cue is spoken by the breathing voice (PauseCue, pause_voice.dart:
breathe in/out, each sense, each body step, "Welcome back.") — same
"Voice guide" setting and volume as breathing; a speaker button in the
app bar mutes it (shared setting); leaving stops it.
Ending → "Welcome back." + "How's the weather now?" (→ CheckInSheet) +
Done. Leaving early is fine; nothing is saved (pauses aren't tracked).
Each practice is a small StatefulWidget driven by one
AnimationController (no engine class). `disableAnimations` → no bounce/pop/slide; timers
still run.

**Wind down** (/wind-down, deferred) — close the day in three steps
Offered from 20:00 (`isWindDownTime`): first row of Home's Mindfulness
card and a card atop the Mindfulness tab; always reachable by route.
GlassPageScaffold, journalAccent: "Let the day go, one step at a time."
then one card of steps — Review today (→ AddJournalSheet review),
Breathe 4-7-8 (→ breathing session), Tomorrow's word (→ IntentionSheet
`tomorrow: true`, saved under tomorrow's day — it is today's word at
midnight). Each step ticks itself off from the data
(`windDownProgressProvider`: a review entry today, a session started
after 17:00 today, tomorrow's word set), so it works out of order and
survives leaving; a numbered badge turns into a check, the next step gets
"Start". All done → moon, "Sleep well. The day is done. You did enough."

**Weekly reflection** (AI, opt-in per tap)
"Reflect on my week" card on the Mindfulness tab (under A good memory).
Nothing leaves the device until it's tapped. `buildWeekSummary`
(mindful/domain/weekly_reflection.dart, pure): the last 7 days' journal
entries (type, mood, text cut to 400 chars, newest 20), check-ins
(weather + tags), words of the day + reflections, routines (days done
of 7) and breathing (sessions, minutes) — no names or emails; empty →
SnackBar "Write a journal entry or check in first…". Prompt is ARB
`weeklyReflectionPrompt({data})` (reply in the app language; kind, never
judging, no medical advice). Result `WeeklyReflection {summary,
highlights (2–3), suggestion, question}` → WeeklyReflectionSheet ("Your
week": Good moments, Something gentle to try, A question to sit with;
"AI reflections can be off. Kept only in this device's AI history."). Flow mirrors money
advice: AI activity pill, notification 4004 (payload
`weekly_reflection` → /home/journal), retries, one at a time.

**Journal prompts** (AI, opt-in per tap) — AddJournalSheet's "Suggest a
prompt" (lightbulb, aiAccent) asks `suggestJournalPrompts` (20s) with
`buildPromptContext`: entry type, today's latest weather and word, the
last 3 entries' openings. Three prompts come back as chips; picking one
becomes the body's hint and is saved as the entry's title (tap again to
drop it). Failure → SnackBar; the sheet stays usable.

**Where they show**
- Home Mindfulness card (top → bottom): Inner weather row (forecast or
  "How's the weather inside?" + "Check in"), plan, review, breathing,
  "1-minute pause" (→ /pause).
- Mindfulness tab: **Inner weather** section first (forecast + This week +
  "Check in"), then Today's journal, then Breathing (whose card gains a
  "1-minute pause" row on top). Two-pane: in the left column, same order.
- Write menu on Mindfulness gains "Check in" (4th item).

Not yet: weather on widgets, intention history view,
bell window or quiet days, Drive backup of check-ins / intentions.

### Exercise (breathing)
No tab of its own — BreathingSection on Mindfulness.

Exercises (`BreathingExercise`; JsonValue stored, `name` in the route):

| Enum | Json | Pattern |
|---|---|---|
| equal | equal | Inhale 4 · Release 4 |
| box | box | Inhale 4 · Hold 4 · Release 4 · Hold 4 |
| fourSevenEight | 4_7_8 | Inhale 4 · Hold 7 · Release 8 |
| holdTest | hold_test | Inhale 5 · Hold (until Release tapped) · Release 5 · Breathe normally 20 |
| custom | custom | user counts: inhale/exhale 1–20, holds 0–20 (0 skips); default 4/2/6/0, edited in CustomPatternSheet |

Phases: inhale, hold, exhale ("Release"), holdEmpty ("Hold"), rest
("Breathe normally"); `seconds: null` = open-ended.

**BreathingSessionScreen**: top bar (back, name + steps, sound button),
BreathingCircle (disc grows on inhale, holds, shrinks on release, min 55%;
progress ring; ripple per step change, stronger per cycle), stats (time,
cycles, best hold), controls Start → Pause/Finish (Release during an
open-ended hold) → Resume/Finish. Tapping the circle does the same as the
primary pill (`primaryAction`); idle it reads "Tap to start", as the
pause practices do.
- `BreathingEngine` (domain, pure, `tick(delta)` / `release()`) driven by
  `BreathingSessionController` from a Ticker.
- Leaving by any route saves (PopScope); app hidden → paused; screen kept
  awake. Sessions < 10s aren't saved; else SnackBar "Session saved · 3m ·
  12 cycles". `BreathingSessionSaver` holds container + messenger (the
  screen pops first).
- `disableAnimations` → no ripples.

**Sound** (SoundSettingsSheet; live + persisted, sliders on release):
- Voice guide (BreathingVoice): plays a pre-recorded clip of the step word
  in the app language — assets/voice/<en|id>/<inhale|hold|exhale|rest>.mp3
  (both holds share `hold`; other languages → en), via audioplayers with
  mixWithOthers so it plays over the ambience. Previous word is cut off,
  never queued. Same voice on every device (no platform TTS).
- Clips are made with Gemini TTS (voice Achernar,
  gemini-3.1-flash-tts-preview) by `tool/gen_voice_clips.py`, from the
  ARB words the screens show (`breathingPhase*`, the pause's cues) —
  **re-run it after changing those words** (`--force` to redo all, e.g. a
  new voice). It asks for a language's missing clips in one request and
  cuts the audio at the longest pauses between phrases. Needs `GEMINI_API_KEY` (AI
  Studio) in the shell, never in .env; the free tier allows 10 TTS
  requests a day per model. `tool/gemini_tts.py` makes one-off clips;
  `tool/tts.py` does the same via Cloud TTS (needs billing).
- Ambience: Off / Rain / Ocean / Wind / Calm drone — looping
  assets/ambience/*.wav (seamless 20s 22.05kHz mono WAV; AAC/MP3 padding
  gaps on loop). Pauses/stops with the session.
- Failures are logged; the session continues silently.
- `BreathingPreferences` (voice on 0.8, rain 0.5, custom pattern) in
  secure storage `breathing_preferences`; device-local.

**ExerciseActivityScreen**: stats (sessions, time spent, day streak ending
today or yesterday) + month calendar tinted by minutes (25% → 75% at 10+
min); tap a day for its summary.

**Data**: BreathingSessionRepository — Hive box `breathing_sessions`,
optimistic, upsert (retries never fail on duplicate id); SyncService retries
pending + refreshes, keeping pending rows. Times stored UTC, grouped by
local day.

### Money (/home/money)

**Model**
- `BudgetSettings`: one row per period (`BudgetType` daily < weekly <
  monthly < yearly — declaration order is the rule), amount, currency
  (shared across budgets). `rangeEndingToday(now)`: today / this Monday /
  the 1st / Jan 1 → today.
- `MoneyEntry`: type (spending | income), amount, category, note,
  `budgetPeriod` (spending type; null = everyday; always null for income),
  `visibility` (shared | private, default private), date, syncStatus.
- Categories (stored in English, labelled at display): spending — Food,
  Transport, Shopping, Health, Entertainment, Bills, Education, Travel,
  Other; income — Salary, Freelance, Investment, Gift, Other.
- Amounts shown as whole units everywhere (`formatMoneyAmount`, `#,##0` in
  the app locale). No currency conversion.

**Spending type rule**: a bill counts only toward budgets at least as long
as it (`period.index <= budget.index`) — e.g. rent as a monthly bill lowers
monthly + yearly but not daily/weekly; everyday counts toward all.
`spendingTowardBudget(entries, budget)` (money_entry.dart) is the only
place this is computed (getRemaining, gauges, recap "budget used"). Income
never offsets a budget. Non-budget totals (spent, charts, AI) count every
entry.

**Tab layout** (CustomScrollView + RefreshIndicator — pull or opening the
tab refreshes the partner's spending):
- Header "Money" + refresh button (off phones) + partner button →
  `openMoneyPartner` (link sheet, or PartnerSheet when linked).
- **Budget card**: "Budget" + gear → BudgetSettingsSheet; 2-column grid of
  BudgetProgressTiles (period, remaining, used bar + %, color green ≤ 50%,
  amber > 50%, red at 100%); first row only, "Show N more/less"; "+ Weekly
  · Yearly" link for unset periods. None set → IntroCard "Set a budget".
  Draws nothing until budgets load (no intro flash).
- Remaining line: "You have X left" / "Over budget by X", "as of today".
- **Partner card** (while linked): You / <name> (shared) / Together this
  month → PartnerSheet.
- **Recap** (collapsible, this month): spending-by-category bars, income
  vs spending + net, top category, "Previous months ›" →
  MoneyRecapHistorySheet, "AI advice" pill.
- **Entries**: scope pills while linked (Together | You | <partner>,
  `moneyScopeProvider`) + period pills (Today | This Week | This Month |
  All, `moneyPeriodProvider`, default month). Day headers ("Today",
  "Yesterday", "Mon, Oct 26") with +income / −spending totals; lazy
  `SliverList.builder` over `buildMoneyListItems`. Entry card: category
  icon circle (red / green), title = note or category, one meta line
  (category when the note took the title, "Monthly bill", "Shared",
  "<partner>" — no date, the day header has it), signed amount, unsynced
  dot. Partner entries carry an initial badge and are read-only. Tap →
  detail; long press → Edit / Delete. No entries → IntroCard "Record your
  spending". Rows already shown stay up while a new period loads.
- Two-pane: left = budget, partner, recap (expanded); right = pills + list.

**Mindful spending** (optional, own spending only)
- AddMoneySheet (Spending) adds "Need or want? (optional)" chips — Need /
  Want / Impulse — and "How did you feel? (optional)" — the six inner
  weathers, each icon labelled; tap again to clear (SpendingMoodPicker).
- Stored beside the entry, not on it (MoneyEntry is Freezed and can't be
  regenerated): `SpendingMood` {entry_id, need?, weather?} in table
  `spending_moods` (FK on delete cascade), Hive account box
  `spending_moods`, optimistic + retried after money entries (a mood
  can't land before its entry). Untagging deletes the row.
- MoneyDetailSheet: "Impulse · Tense" line. Month recap (tab + cashflow
  history): "Mindful spending" — tagged totals per need, and "Impulse
  buys came most on Tense days." once a weather repeats (≥ 2). Pure:
  `mindfulSpending` (money/domain/spending_mood.dart). Not sent to AI
  advice, not shared with the partner.

**MoneyRecapHistorySheet** ("Cashflow history"): month header paging only
through earlier months with entries (`moneyHistoryMonths`), a spending
calendar (days tinted by spend, tap for the day's total), that month's
recap + AI advice.

**Sheets**
- AddMoneySheet: Spending | Income toggle (`defaultType`); big amount
  field using the in-sheet `AmountKeypad` (system keyboard suppressed —
  1–9, 000, 0, ⌫ (long-press clears), "Next" → note; max 10 digits);
  note; category chips; spending type chips (Spending only, with a line on
  what it counts toward); "Who sees it" (Spending + linked only; default
  Shared while linked, else Private); date; "Save". Header, Save and keypad
  are pinned, only the form scrolls; scrolling it tucks the keypad away
  (tap the amount to bring it back). Title "New entry"; edit mode: "Edit
  entry", pre-filled.
- MoneyDetailSheet: type, amount, category, spending type + what it counts
  toward, visibility, note, date; ⋯ → Edit / Delete. Partner's entry: no ⋯,
  "Added by <name>".
- BudgetSettingsSheet: one section per period (amount + "Save <period>",
  empty skipped), shared currency picker (USD, EUR, GBP, SGD, IDR, MYR,
  THB, JPY, AUD, CAD). Upsert on `user_id,budget_type`.

**Linked partner** (one partner max; e.g. a couple):
- LinkPartnerSheet: "My code" — `create_money_link_invite` → 8-hex code
  valid 10 min, QR `mindful-link:<code>` + "A1B2-C3D4", polls every 3s,
  pops with "Linked with <name>". "Scan code" — mobile_scanner (phones +
  web over HTTPS) and/or a typed code → `accept_money_link`. Errors:
  invalid/expired, own code, already linked, offline.
  `MoneyLinkInvite.parseCode` accepts QR text or typed codes.
- While linked: shared spending appears on the partner's tab and **counts
  toward both people's budgets** (`getRemaining` adds the partner's shared
  spending with the same spending-type rule). Private stays private; income
  is never shared. PartnerSheet → Unlink (both rows removed; nothing
  deleted).
- Recap and cashflow history stay personal; AI advice also gets the
  partner's shared spending as context.
- Data: `MoneyPartnerRepository` (Hive `money_partner` +
  `partner_money_entries`, account boxes) refreshed by SyncService, on tab
  open and on pull. `SupabaseMoneyDatasource.getEntries` filters
  `user_id = me` — RLS also returns the partner's shared rows, which must
  never enter the own cache.
- Not yet: multiple partners, editing partner entries, realtime, partner
  data on Home/widgets, a shared budget.

**AI advice** (money_advice_flow.dart → MoneyAdviceSheet): for one recap
month. `buildMoneyAdviceSummary` sends: period, totals, per category, per
spending type, per month, newest 60 entries, budgets + what counted toward
each, days in range; while linked, shared/private split and the partner's
shared spending (the partner is only "partner" — name/email never sent).
Fixed-format numbers/dates, English category names. Prompt is ARB
`moneyAdvicePrompt({data})` so the reply is in the app language; it aims
tips at everyday spending and never blames the partner. Result
`MoneyAdvice { summary, spendingInsights (2–4), savingTips (3–5) }`,
not saved with the money data — only in the device-local AI history,
where its row reopens it. Flow mirrors the food scan (pill, notification 4003, retries).
No entries → SnackBar "Add some spending or income first…"; already
running → "Still working on your advice…".

### AI Lab (/home/ai) — experimental
Always-visible ExperimentalBanner ("AI estimates may not be accurate…
not medical advice"), then one "AI features" list (AiFeaturesCard), a row
each: Food Calorie Checker ("Scan" — phones pick camera or gallery in a
sheet; elsewhere straight to the gallery), Money advice (this month →
money advice flow), Reflect on my week, Journal prompts (opens
AddJournalSheet, where "Suggest a prompt" is). Phone: then "Recent scans"
(last 10 FoodScanCards) and the AI history preview. Two-pane
(SplitTabLayout): the features on the left, the whole AI history on the
right — saved scans included, so no Recent scans list there.

**Gemini**
- Calls go through Edge Function `gemini-proxy` (holds `GEMINI_API_KEY`;
  forwards only `models/gemini-*:generateContent` with the user's JWT and
  returns Google's response unchanged). A native build with the key in
  .env talks to Gemini directly (transition only — leave it out); web
  always uses the proxy. Never hardcode the key.
- Models (`GeminiService.geminiModels`), in order: `gemini-3.8-flash`
  (thinking low), `gemini-3.6-flash` (low), `gemini-flash-lite-latest`
  (minimal). Move to the next model immediately on 503/"high demand", 429
  quota or 404/"no longer available"/"is not found". If all fail busy,
  the first busy error stands and `runWithRetry` takes over. Timeouts and
  other errors don't fall through.
- `GeminiThinkingClient` adds `thinkingConfig.thinkingLevel` (and
  `mediaResolution MEDIUM` for food scans). A 400 naming a field resends
  without it (or with the next thinking level) and that per-model client
  stops sending it. JSON response mime type; money advice
  `maxOutputTokens` 1024. Reply time + token counts are debugPrint'd.
- `analyzeFood(Uint8List)` → `FoodAnalysis?` (null = not food): foodName,
  calories, protein, carbs, fat, fiber, confidence (high|medium|low),
  servingNote, healthNote, ingredients. Timeout 30s (advice 60s).
- Errors → `FoodScanException(type, message)`, types notFood,
  networkError, apiError, busy, timeout, unknown. `_classifyApiError`
  reads the SDK message: invalid key, UNAVAILABLE/high demand (busy),
  RESOURCE_EXHAUSTED/quota (busy), NOT_FOUND, PERMISSION_DENIED, else
  generic. Raw errors are only debugPrint'd.
- `ImageCompressionService`: quality 75, short side 768; > 4MB → quality
  50. Pickers request max 1536px so originals are never decoded full-size.

**Scan flow** (`scanFood`, food_scan_flow.dart) — non-blocking, one at a
time ("Still analyzing your last photo…"):
1. AI activity pill "Analyzing your food…" + progress notification 4002.
2. Compress (failure = final, not retried).
3. `runWithRetry` (food_scan_retry.dart): busy/timeout retry after 5s,
   15s, 30s, 1 min (5 attempts), updating pill + notification "attempt
   N/5".
4. Success → cancel notification; null → SnackBar "Couldn't identify
   food…"; else the pill becomes "Food result ready — tap to view" →
   FoodResultSheet (name, serving, confidence badge, kcal hero, macro
   cards, ingredients, health note, disclaimer, Discard / "Save scan" →
   `food_scans`). Never pops a sheet on its own.
5. Final failure → clear pill; if it had retried, a failure notification
   with "Retry" (reopens /home/ai); SnackBar with the classified message.
Holds the root navigator/messenger/container, since it outlives the tab.

**AI history** (AiRequestLog, shared/services/ai_request_log.dart)
- Every Gemini request is recorded by `GeminiService` itself — each
  attempt (retries are separate rows), every kind (food scan, money
  advice, weekly reflection, journal prompts): kind, start (UTC),
  duration, outcome (success / empty = not food / failed + error type),
  the model that answered and models tried, prompt/reply tokens, and a
  short summary (food name + kcal, advice's opening line). Money advice
  and weekly reflections also keep their full reply (`result`), so their
  rows reopen the same sheet read-only; scans open the saved scan; journal
  prompts aren't reopened. Requests logged before that change have no
  reply to reopen. Logging never throws.
- Hive box `ai_requests` (account box, cleared on sign-out), newest
  200 kept. Device-local: not synced, not backed up.
- Saved food scans are folded in (`mergeAiHistory`,
  ai/domain/ai_history_merge.dart; last 100 scans): a scan with the same
  food saved ≤ 30 min after a logged request attaches to it (the row
  opens the scan); any other — saved before the log existed or on
  another device — is its own row with no duration. "Clear history"
  clears only the log; scans stay.
- Shown on the AI tab: two-pane → the right column (`AiHistoryView`:
  day headers, one glass card per request, "Clear history" with a
  confirm); phone → `AiHistorySection` under Recent scans (latest 3 +
  "View all" sheet), hidden until the first request.

**AI activity pill** (`aiActivityProvider` + `AiActivityOverlay`, over the
router at top center, max 360): running = spinner + text (ignores
pointer); ready = tap to open the result, × to dismiss. A new request
replaces an unopened result of the same kind. 250ms fade/slide.

**Mindful eating**: FoodResultSheet asks "How hungry were you?
(optional)" above Save — Starving / Hungry / Peckish / Not really (tap
again to clear; HungerPicker). The answer goes to table `meal_hunger`
(scan_id PK, on delete cascade; Supabase-only like scans, best-effort —
a failure loses only the answer) and shows on the scan card's date line
("· Hungry"). "Not really" → SnackBar "Eating without hunger? A
1-minute pause can help next time." with a Pause action (→ /pause). The
read-only history view never asks.

Not: medical advice, a food database, calorie tracking over time, meal
planning, barcode scanning, judging what or when someone eats.

### Monthly recap (/recap/:month)
Story-style look back at one month, computed on demand, never stored.
- **Entry points**: Home banner during the last 3 days of a month ("<Month>
  is almost over — see your recap") and the 1st–3rd ("Your <Month> recap
  is ready" for the previous month) — no dismiss, no seen state
  (`recapMonthForBanner`). Settings → "Revisit a monthly recap": this
  month (so far) + 11 previous.
- **Data** (`buildMonthlyRecap`, pure; in-progress months count up to
  today):
  - routines: check-ins vs possible (per habit per day since creation),
    %, perfect days, longest streak, top routine
  - tasks: completed (by `updated_at` — no completion timestamp), added,
    still open, done rate
  - cashflow: spending, income, net, % of monthly budget (via
    spendingTowardBudget), no-spend days, top category
  - AI: scans, total/avg kcal, most-scanned food (Supabase only, 10s;
    null → "couldn't load")
  - inner weather (recap/domain/weather_recap.dart): check-ins, days
    checked in, bright days (dominant sunny / partly cloudy), most
    common weather, and the routine whose done days averaged ≥ 0.5
    brighter (0 stormy – 5 sunny) than other check-in days, with ≥ 3
    days on each side → "On days you did Gym, your inner weather was
    brighter." Tone counts check-ins (≥ 20 great, ≥ 8 good) — feelings
    are never graded.
- **Tone** per section (great / good / starting / empty) picks an
  encouraging line — never a scolding. Routines/tasks ≥ 80% great, ≥ 50%
  good; cashflow under budget (or net ≥ 0 without one) great, net ≥ 0
  good; AI ≥ 10 great, ≥ 4 good, ≥ 1 starting.
- **Slides**: Intro, Routines, Inner weather, Tasks, Cashflow, AI Lab,
  Outro ("Keep
  going!", Done). Each: accent icon badge, label, count-up hero (1.2s),
  stat chips, motivation card. Segment progress bars + close; auto-advance
  7s; tap right ⅔ next / left ⅓ back; swipe; hold to pause.
  `disableAnimations` → no auto-advance, no count-up.

### Settings (/settings)
Opened only from the Home gear (GlassPageScaffold; back with no history
→ /home/today, as on every GlassPageScaffold page). Rows grouped in glass
cards, Account last:
- Language: System default (<device>) / English / Bahasa Indonesia.
- Glass style: Liquid / Frosted sheet, switches instantly.
- Background: thumbnail + Default / Custom photo → "Choose from gallery" /
  "Reset to default".
- Drive backup: connect/disconnect, last backup, pending count, back up
  now, auto-backup. Drive restore: month picker, preview, warning,
  skip-existing import.
- Notifications (hidden on web): journal 8am and 10pm toggles; mindful
  bell (off / 1 / 3 / 5 a day).
- Monthly recap: revisit.
- Account: photo, name, email, sign out.
- Debug (kDebugMode): reset onboarding; schedule a test notification (id
  9001, 5 min out, same exact/inexact mode as real reminders) — to tell an
  app bug from an OS/device restriction.

---

## 7. Platform integrations

### Notifications
| Id | Purpose |
|---|---|
| 1001 / 1002 | journal 8am / 10pm |
| 2000–2999 | habit reminders (7 per habit, one per weekday) |
| 3000–3999 | task reminders (1 per task) |
| 4001 | budget reset (1st of month) — "New month, new budget…" |
| 4002 | food scan progress/failure (payload → /home/ai) |
| 4003 | money advice progress/failure (payload `money_advice` → /home/money) |
| 4004 | weekly reflection progress/failure (payload `weekly_reflection` → /home/journal) |
| 5000–5034 | mindful bell (≤ 5 a day × 7 days ahead) |
| 9001 | Settings debug test |

- Habit/task ids come from `NotificationIdAllocator` (Hive-backed): stable
  per item, allocated on first schedule, freed only on permanent delete
  (`forgetHabitReminder` / `forgetTaskReminder`). Complete/archive/edit use
  `cancel*Reminder` and keep the id. (Index-based ids used to clobber other
  items' reminders on delete.)
- Reminders are reconciled on every start (`taskRemindersProvider`,
  `habitRemindersProvider`, `journalRemindersProvider`, read from
  router.dart) since the OS can drop alarms.
- Habit notifications have action buttons; task ones a "Mark done" action.
  Progress notifications: ongoing, silent, Importance.low.
- Android icons: small `@drawable/ic_stat_notification` (white-on-alpha
  silhouette — never `@mipmap/ic_launcher`, which renders as a white blob),
  tinted `#D9824F`; large `ic_notification_large`. Both listed in
  res/raw/keep.xml.

### App shortcuts (quick_actions)
New Journal Entry, New Task, New Habit, Add Money (spending) → their add
sheets. Titles localized and re-set when the language changes.

### iOS App Intents (Back Tap / Shortcuts / Siri)
Back Tap can only run a Shortcut, so AppDelegate.swift (iOS 16+) exposes
`AddSpendingIntent` ("Add spending", opens app) via `MindfulShortcuts`
(Siri: "Add/Log spending in Mindful"). MethodChannel `mindful/app_actions`:
native → Dart `action` ('addSpending'); Dart → native `takePendingAction`
for cold starts. `listenForAppIntentActions` (app_intent_actions.dart)
waits for a /home tab (`runWhenOnHome`) before opening AddMoneySheet — a
sheet opened on splash/login is torn down by the redirect. User setup:
Settings › Accessibility › Touch › Back Tap › Triple Tap › "Add spending".
English only (native strings).

### Home & lock screen widgets (home_widget)
widget_service.dart writes data on every app open and after every write
(money, budgets, partner refreshes included). Copy is pushed in the app
language (`label*` keys from ARB `widget*`). Deep links:
- `mindful://home/tasks`, `home/habits` → Tasks & Routines tab;
  `home/money` → Money tab
- `open-habit?habitId=` → tab, then /habits/:id;
  `open-task?taskId=` → TaskDetailSheet
- `log-habit?habitId=[&action_label=]`, `unlog-habit?habitId=`
- `open-write-sheet`, `add-spending`
Handled by `navigateFromWidgetUri` (sheet_navigation.dart), waiting for a
/home tab first.

Widgets (Android is the reference; iOS mirrors it):
- **Medium 4×2**: Routines column ("X/Y done") | Todo column (tasks due
  today/overdue); Todo + divider hidden when nothing is due; pencil button
  → write sheet.
- **Small 2×2**: first-add chooser "Todo" / "Routines" (`smallWidgetMode`,
  default tasks); title + X/Y, list, "N remaining".
- Routine rows: icon square, name, then done check (tap → unlog) / up to 2
  action pills (tap → log action) / empty circle (tap → log done). Icon,
  square, pills and check in the routine's own color (Android recolors
  white-alpha drawables with `setColorFilter`, since RemoteViews can't tint
  backgrounds before API 31); habitAccent if the color won't parse. Rest
  of an actionless row → open-habit.
- Android background: widget_glass_background.xml — GlassCard rebuilt as a
  layer-list (RemoteViews can't blur): 70% navy base, teal/blue glows, 6%
  frost, sheen, 0.5dp hairline, 18dp radius. Colors `widget_glass_*`.
- **Android black & white** (no iOS counterpart): white text/glyphs
  straight on the wallpaper, aligned like a list launcher (sizes
  `widget_mono_*` in dimens.xml). **Mono 4×5** (MindfulMonoWidget): Todo
  over Routines, same data and taps as medium; rows via the shared
  factories with `EXTRA_MONOCHROME`. **Today's spending 4×1**
  (MindfulBudgetWidget): spent today (own spending incl. bills) + daily
  budget used bar (when set) + round "Add spending" button
  (→ `add-spending`); left side → `home/money`. A stale `spendingDate`
  shows 0. Updates every 30 min.
- **iOS** (ios/MindfulWidgets/, iOS 17+, every .swift in that folder is
  compiled): App Group `group.com.guswira.mindful.widget` (main() calls
  `HomeWidget.setAppGroupId` — without it every save fails). Kinds:
  MindfulMediumWidget, MindfulSmallWidget, MindfulLockScreenWidget (routines
  X/Y gauge), MindfulRoutineLockScreenWidget. Differences: routine
  controls are interactive `Button(intent:)` that log in place; no
  scrolling (medium 3 rows, small 2); 1 pill in half-width columns; small
  widgets link per widget, not per row; URLs need a `homeWidget` query
  item; counts recomputed in Swift from templates.
- **iOS routine lock screen widget**: pick a routine (SelectRoutineIntent)
  or none. Rectangular shows the routine + control (+ pills), or "Routines
  X/Y" + first 2; circular shows one routine's icon in a ring.
- **iOS tap queue**: the extension can't reach Hive/Supabase. RoutineStore
  flips the routine in the shared `habits` JSON (instant redraw) and
  appends `{habitId, date, actionLabel|null, undo}` to `pendingHabitLogs`.
  The app replays it (widget_habit_log_sync.dart) on sign-in and every
  resume: clear first, then `logAction` / `unlog` with `on: date`. Unknown
  habits skipped; unknown action → plain done. `habitsDate` older than
  today reads as nothing done.

---

## 8. Web

Same app via Flutter web, hosted as static files on Cloudflare Pages (not
Supabase Storage — it serves .html as text/plain and has no SPA rewrites).
`tool/build_web.sh` builds (WebAssembly by default; `--no-wasm`,
`--no-deploy`, `--preview`) and runs `wrangler pages deploy`; it refuses
to build while .env contains `GEMINI_API_KEY` (every web asset is public).
`web/_redirects` → index.html (path URL strategy); `web/_headers` keeps
index/bootstrap/service worker/`/assets/*` uncached (no content hashing —
deferred imports break `--web-content-hash`).

**Load speed**
- index.html paints a loader immediately: the tagline (ARB
  `loginTagline`, keep in sync; Bahasa for Indonesian browsers) and, after
  1s, a spinner. Returning visitors (localStorage `mindful.loadedBefore`)
  see just navy. router.dart fades it out (`window.mindfulHideLoader`)
  after the first real screen paints — on a Home tab, after that tab's
  cached data (`_tabData`, up to 1.5s); 10s backstop.
- Preconnects (gstatic, fonts, Supabase origin injected by build_web.sh);
  an inline script preloads the main file + renderer flutter.js will pick
  (mirrors Flutter 3.50's rules — re-check after upgrades) and defines
  `window.mindfulWasmAllowList` (Safari 26.2+ / Firefox 147+ opted in).
  Fonts, FontManifest, MaterialIcons and .env are `<link rel=preload>`.
- google_sign_in isn't initialized at launch on web (100 KB script);
  Drive and sign-out initialize it on first use.
- main() runs independent startup steps in parallel.
- Single-threaded by decision: COOP/COEP would enable skwasm threads but
  break the GIS popup Drive uses.
- Every web dependency must work under dart2wasm **at runtime** (hive 2.x
  compiled but threw). Smoke-test a `--preview` deploy's console.

**Auth**: google_sign_in v7 has no browser `authenticate()`, so web uses
`signInWithOAuth` redirecting to the page origin (`signIn` returns false;
the spinner stays until the page leaves). Drive asks GoogleSignIn's
`authorizationClient` for the scope in a popup; the token lives in the page
(disconnected after reload). Setup: Supabase site + redirect URLs (incl.
`http://localhost:<port>`), and the same origins + Supabase callback on the
Google Web OAuth client.

**Files**: no file system — photos read as bytes (`XFile.readAsBytes`),
drawn with PickedImage (blob: URL); custom background as a data: URI in
Hive. Storage: Hive → IndexedDB, secure storage → encrypted localStorage.

**Hinges**: Flutter web reports no display features, so `WebDisplayFeatures`
(shared/web/viewport_segments.dart, outermost in MaterialApp.builder) reads
the browser's Viewport Segments API (`window.viewport.segments`) and adds the
hinge / fold to MediaQuery — two-pane split and the bar off the hinge work as
in the native app. No API (or one segment) → nothing added.

**Not on web**: notifications/reminders (rows hidden via `kIsWeb`),
home/lock widgets, shortcuts, App Intents, camera source (gallery only).

---

## 9. Localization

English (`en`, fallback) and Bahasa Indonesia (`id`). **All** user-facing
copy — screens, sheets, SnackBars, tooltips/semantics, notifications,
shortcut titles, AI errors and prompts — comes from lib/l10n/app_en.arb
(template) + app_id.arb, via `context.l10n.x` or `currentL10n.x` (no
context). Never edit lib/l10n/generated/.

- core/l10n/: `AppLanguage { system, english, bahasa }`,
  `resolveAppLocale()` (other device languages → English);
  `AppLanguageController` (keepAlive, `restore()` before runApp,
  `select()` persists to secure storage `app_language`);
  `setCurrentAppLocale()` also sets `Intl.defaultLocale`.
- date_symbols_subset.dart is generated by tool/gen_date_symbols.py (en,
  en_US, id only); `initializeAppDateFormatting()` replaces intl's
  all-locale version. Re-run after upgrading intl or adding a language.
- Changing the language rebuilds the UI, re-sets shortcut titles and
  re-schedules journal/habit/task/budget notifications.
- Not translated: user content, quotes, stored values (categories, moods,
  user action names), currency codes, logs, native widget/intent strings.
- Bahasa: casual "kamu". Glossary: Tugas, Kebiasaan, Jurnal, Keuangan,
  Anggaran, Pengeluaran, Pemasukan, Runtutan (streak), Pengaturan,
  Pengingat, Lab AI.

---

## 10. UI conventions

- **No emoji** in UI or copy — flat Material icons (outlined/rounded)
  tinted with the feature accent. Exception is data: routine icons are
  stored as their preset emoji and every surface maps the 20 presets to a
  flat icon (app HabitIcon, Android RoutineIcons.kt + ic_routine_*.xml,
  iOS RoutineIcon.swift — keep the three in sync); a non-preset emoji is
  drawn as-is. Other icon maps: `moodIcon`, `journalTypeIcon`,
  `categoryIcon`.
- A routine's icon, pills and done state use its own color
  (`routineColorOf`); habitAccent is the fallback and section accent.
- BlobBackground + RepaintBoundary on every main screen; GlassCard for all
  content cards.
- Full pages outside the shell use GlassPageScaffold (transparent AppBar,
  `extendBodyBehindAppBar`, body in SafeArea).
- Empty feature lists use IntroCard (icon + what it is + why + the action
  that starts it) — never a bare "No X yet".
- Unsynced dot: small and subtle.
- Respect `MediaQuery.disableAnimations` everywhere motion is decorative.
- **Gentle streaks** (shared/domain/gentle_streak.dart — the only streak
  rule: routines, breathing, recap): one missed day a week is a rest day —
  kept, not counted; two misses in a row (or two rests within 7 days) end
  it. Today still open counts back from yesterday, which may be the rest.
  A broken streak reads "Fresh start", never 0; the routine detail notes
  "One rest day a week won't break a streak." (Native widgets' journal
  streak is still strict.)

---

## 11. Setup & assets

**Supabase**: new project → run supabase/schema.sql → Auth › Google
provider (client id + secret) → private Storage bucket `photos` with RLS →
`supabase secrets set GEMINI_API_KEY=…` + `supabase functions deploy
gemini-proxy`.

**Secrets** (never commit):
- `.env` (template .env.example): SUPABASE_URL, SUPABASE_ANON_KEY,
  GOOGLE_SERVER_CLIENT_ID — nothing secret, it's public on web.
- ios/Flutter/Secrets.xcconfig (template .example): GOOGLE_IOS_CLIENT_ID +
  reversed form → Info.plist.

**pubspec assets**: `.env`, `assets/quotes.json`, `assets/ambience/`,
`assets/voice/en/`, `assets/voice/id/`.
Android build.gradle.kts sets `androidResources.ignoreAssetsPattern` to
AGP's default minus `.*` — otherwise `.env` is dropped from the APK.

**Icons** ("Ripple Horizon": bg #1E3B3F, sun #D9824F, ripples #A9C7B5,
horizon #F1E9D8):
- iOS: assets/icon/app_icon.png (1024, no alpha) → `dart run
  flutter_launcher_icons` (ios only; `android: false`).
- Android launcher: committed by hand — mipmap-* PNGs + adaptive XML with
  a monochrome vector (`ic_launcher_monochrome`, ~44dp inside the 72dp
  safe zone) for themed icons.
- Web: favicon + Icon-192/512; Icon-maskable-* are full-bleed with the
  artwork at 72%.

---

## 12. Non-goals (for now)

- No custom backend, Firebase, Apple Sign-In, or third-party animation
  packages.
- No sync conflict resolution beyond skip-existing restore.
- Money: no bank integration, recurring transactions, currency conversion,
  per-category budgets, CSV export or separate shared budget. AI advice is
  not financial advice and is kept only in the device-local AI history.
- AI Lab: see its "Not" line.
- Recap: not stored, no notification, no preferences, no sharing.
- Mindful moments: no streaks or scores for moods/intentions, no
  tracking of pauses; AI only reads moods/journal when the user taps
  Reflect or Suggest a prompt; replies are kept only in the device-local
  AI history.
- Exercise: breathing only; no reminders, no Monthly Recap/Home stats, no
  custom ambience upload, no Drive backup, no background playback.

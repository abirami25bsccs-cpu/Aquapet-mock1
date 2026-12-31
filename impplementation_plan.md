# Aquapet — Implementation Plan (Approved)

## Assumptions (from brief)
- **App:** Aquapet (Flutter mobile app; project lives in Source-Code/, package renamed from ainwater_calculator to quapet during implementation).
- **Description:** An aquarium management app that helps hobbyists track tanks, livestock, water quality, maintenance, and feeding in one place.
- **Outcome (“healthy aquarium”):** When opened, the user can see tank health at a glance, know what maintenance is due, log water tests/feeding quickly, and follow guidance to keep parameters in safe ranges.
- **Platform/scope:** Android-first Flutter app (existing scaffold has Android/web), local-first, offline-capable, no account/backend required for v1.
- **Constraints:** Material 3 UI, clean folder structure aligned with existing lib/ layout, real screenshots/changelog per template workflow.

## 1) Screens (MVP + planned)
| # | Screen | Purpose |
|---|---|---|
| 1 | **Splash / App Shell** | App launch, bottom navigation shell (Dashboard, Tanks, Schedule, Guide). |
| 2 | **Dashboard (Home)** | “Healthy aquarium” overview: tank cards, overall status (Good/Attention/Risk), next due tasks, recent alerts, quick actions. |
| 3 | **Tank List** | All aquariums with photo/icon, type (fresh/salt/planted), volume, health badge. |
| 4 | **Add/Edit Tank** | Create/update tank profile (name, type, volume, dimensions, start date, image/emoji). |
| 5 | **Tank Details** | Tank summary: current parameters, inhabitants, equipment, recent logs, quick log buttons. |
| 6 | **Water Test / Parameter Log** | Log readings (pH, temp, ammonia, nitrite, nitrate, GH/KH, salinity optional); show safe-range indicators. |
| 7 | **Parameter History** | Charts/trends per parameter per tank with safe-range bands and filter by date. |
| 8 | **Inhabitants (Livestock/Plants)** | List/add/edit fish, invertebrates, plants; quantity, notes, compatibility tag. |
| 9 | **Maintenance Schedule** | Upcoming/overdue tasks (water change, filter clean, test water, etc.); calendar/list view. |
| 10 | **Add/Edit Task & Reminder** | Task type, frequency, due date/time, linked tank, reminder toggle. |
| 11 | **Maintenance/Feeding Log** | Log completed maintenance or feeding (type, amount, notes, timestamp). |
| 12 | **Guide / Care Tips** | Offline care guidance: cycling basics, safe parameter ranges, troubleshooting by symptom. |
| 13 | **Settings** | Theme (system/light/dark), units (°C/°F, L/gal), notification preferences, about/data reset. |

## 2) Features
### Core (healthy-aquarium outcome)
- **Tank profiles:** multiple tanks with type/volume/setup details.
- **Water parameter tracking:** quick log + history + safe-range status (color-coded).
- **Health status engine (rule-based):** computes Good/Attention/Risk from latest parameters, overdue tasks, and last water-change date.
- **Maintenance scheduling:** recurring/one-off tasks, due/overdue badges, completion logging.
- **Feeding log:** record feeding events and schedule reminders.
- **Livestock & plant tracking:** per-tank inventory and notes.
- **Dashboard insights:** next actions, overdue count, recent parameter snapshot.
- **Local reminders/notifications:** due-task reminders (local notifications).
- **Search/filter:** filter tanks/tasks/logs by tank, type, date.

### UX/quality
- **Offline-first:** all core features work without network.
- **Empty/loading/error states:** friendly guidance for first-time setup.
- **Validation:** numeric ranges for parameters/volume, required-field checks.
- **Seed/demo data (optional dev toggle):** sample tank for first-run preview.
- **Accessibility basics:** readable contrast, scalable text, tap targets, semantic labels.

## 3) Database (local, structured)
**Primary DB:** sqflite (SQLite) via a thin repository layer.  
**DB file:** quapet.db (versioned migrations).

| Table | Key fields |
|---|---|
| 	anks | id (PK), 
ame, 	ype (freshwater/saltwater/planted/brackish), olume_liters, start_date, image_path, 
otes, created_at, updated_at |
| inhabitants | id, 	ank_id (FK), 
ame, species_type (fish/invertebrate/plant), quantity, dded_date, 
otes |
| parameter_logs | id, 	ank_id (FK), logged_at, 	emperature_c, ph, mmonia_ppm, 
itrite_ppm, 
itrate_ppm, gh, kh, salinity_ppt, 
otes |
| maintenance_tasks | id, 	ank_id (FK, nullable for global), 	itle, 	ask_type, requency_days (nullable), due_at, eminder_enabled, is_active, created_at |
| maintenance_logs | id, 	ank_id (FK), 	ask_id (FK nullable), ction_type (water_change/filter_clean/feed/other), completed_at, mount, 
otes |
| care_guides (optional/static cache) | id, category, 	itle, content, safe_ranges_json (or bundled JSON instead of table) |

**Indexes:** parameter_logs(tank_id, logged_at), maintenance_tasks(tank_id, due_at), maintenance_logs(tank_id, completed_at).  
**Integrity:** FK constraints ON, cascade delete for tank-owned records (with confirm UX).

## 4) Offline storage
- **Structured data:** SQLite (sqflite) for tanks/logs/tasks/inhabitants (source of truth, fully offline).
- **Light settings/preferences:** shared_preferences for theme mode, units, onboarding-seen, notification toggles.
- **Images/files:** tank photos stored in app documents directory (path_provider); DB stores file path only.
- **Bundled static content:** care guides/safe-range defaults shipped as local JSON asset (no network).
- **Notifications:** local schedule persisted by OS + mirrored task data in SQLite (re-schedule on app start).
- **Backup/export (optional later milestone/stretch):** JSON export/import of DB records to local file.

## 5) Material 3 themes
- **Material 3 enabled:** useMaterial3: true (ThemeData / ColorScheme).
- **Color system:** ColorScheme.fromSeed with aquatic seed (teal/aqua, e.g. #008C9E); semantic status colors mapped for health badges.
- **Light & dark themes:** full light/dark ColorScheme + matching surfaces, cards, navigation bar, FAB, chips.
- **Theme mode:** System / Light / Dark (persisted in shared_preferences).
- **Typography:** Material 3 type scale (	extTheme) with clear hierarchy for dashboard metrics.
- **Components:** NavigationBar, Card, Filled/Tonal buttons, FloatingActionButton, Chips, SegmentedButton, Date/Time pickers, SnackBars, Dialogs, ListTile.
- **Shape/motion:** rounded M3 shapes, subtle transitions; consistent spacing (8pt grid).
- **Dynamic color (optional enhancement):** support dynamic_color on Android 12+ with seeded fallback.

## 6) Folder structure (target, within Source-Code/lib/)
`	ext
Source-Code/
  lib/
    main.dart
    app.dart
    core/
      constants/        # app constants, db/table names, route names
      enums/            # tank type, task type, health status
      extensions/       # date/number/context helpers
    models/             # Tank, Inhabitant, ParameterLog, MaintenanceTask, MaintenanceLog
    services/
      database/         # db_helper.dart, migrations, table schemas
      notifications/    # local notification service
      storage/          # preferences service, file storage
    providers/          # state management (Provider/ChangeNotifier) per feature
    routes/             # app router / route map
    screens/
      dashboard/
      tanks/
      parameters/
      schedule/
      guide/
      settings/
      shell/            # bottom-nav shell
    widgets/
      common/           # empty state, section header, metric card
      tanks/
      parameters/
      schedule/
    theme/
      app_theme.dart
      color_tokens.dart
    utils/              # validators, formatters, health calculator
  assets/
    images/
    data/               # care_guides.json, safe_ranges.json
  test/
    models/
    utils/
    widgets/
`

## 7) Six milestones (with commit checkpoints)
| Milestone | Scope | Deliverable / verification |
|---|---|---|
| **M1 — Foundation & app shell** | Rename/brand to Aquapet, set up M3 theme (light/dark), routes, bottom-nav shell, folder structure, constants/enums, placeholder dashboard. | App runs; shell + theme toggle visible; lutter analyze passes. Screenshot: shell/dashboard. |
| **M2 — Data layer & tank management** | SQLite DB + migrations, models, repositories, preferences service; Tank CRUD (list/add/edit/delete/detail). | Tanks persist offline across restart; DB schema verified. Screenshot: tank list/detail. |
| **M3 — Water parameters & health status** | Parameter log form + history list/chart, safe-range config, rule-based health calculator, dashboard health cards. | Log readings, see status/trends; health updates on dashboard. Screenshot: parameter log/history. |
| **M4 — Maintenance & feeding schedule** | Task CRUD, recurring due-date logic, completion/feeding logs, due/overdue views, dashboard “next actions”. | Tasks persist, mark-done creates log, overdue shown correctly. Screenshot: schedule screen. |
| **M5 — Inhabitants, guide & settings** | Inhabitants CRUD, offline care guide (bundled JSON), settings (theme/units/notifications toggle/reset), polish empty states. | Guide available offline; settings persist; inhabitants shown per tank. Screenshot: guide/settings. |
| **M6 — Notifications, QA & release** | Local reminders for due tasks, final validation/a11y pass, tests (unit/widget for health calc & key flows), build release APK to pk/, README/changelog/screenshots updated. | lutter analyze/	est pass; APK built; “healthy aquarium” dashboard outcome demonstrable. Screenshot: final dashboard. |

## 8) Proposed packages (implementation phase)
- sqflite, path, path_provider (DB/files)
- shared_preferences (settings)
- provider (simple state management; fits scaffold)
- intl (dates/formatting)
- l_chart (parameter charts)
- lutter_local_notifications (+ timezone) (reminders)
- uuid (ids, optional)
- image_picker (tank photo, optional)

## 9) Decisions / defaults
- **State management:** provider (lightweight, fits existing scaffold).
- **DB:** sqflite (simple).
- **Package rename:** ainwater_calculator -> quapet in M1.
- **Notifications:** included in M6 (local reminders).
- **Commit workflow:** follow opencode.json + commit-progression-changelog-builder skill (ask for commit message, commit staged files, prepend CHANGELOG progression entry, separate changelog commit, push both to origin). Conflicted setup docs noted as pre-existing.

**Status:** Approved plan. No further app development started after this save.

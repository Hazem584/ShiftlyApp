# Shiftly

Flutter app for managing workspaces, shifts, attendance, personal tasks and team chat. Managers handle employee schedules and attendance reviews. Employees track their work, request corrections and communicate with their team. English and Arabic are supported, including RTL layouts and light/dark themes.

## Daily workspace shortcuts

Opening Shiftly shows a time-aware illustration. The last role is a visual hint only. Authentication still determines access. Pull to refresh rotates through twelve locally rendered scenes. Use the arrows, swipe, or choose a date to jump to a week in My Shifts. Today returns to the current workspace week. Confirmed check-outs show a shift summary. Device push notifications remain available.

Managers can open Approvals & Attendance from Work. Swipe a team card toward the start of the row to open the profile or toward the end to assign a task when available. The menu offers the same actions. In fixed shift assignment, drag the selected template onto a weekday or tap the weekday chips, then confirm the assignment as usual.

In monthly attendance reports, expand the previous-month comparison to load the earlier month. Each metric expands to show both totals for the selected employee or the whole team. A current month may still be incomplete. This view leaves the active payroll report and export unchanged.

## Run locally

Use the Flutter SDK compatible with `pubspec.yaml`, Android Studio or Xcode, and the same Supabase project as Shiftly Backend.

```sh
flutter pub get
```

Copy `config/dev.example.json` to `config/dev.json`. Set `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` and `SHIFTLY_API_BASE_URL`. The API URL ends in `/api/v1`. On the Android emulator, use `10.0.2.2` to reach a local API.

```sh
flutter run --dart-define-from-file=config/dev.json
```

For production, copy `config/prod.example.json` to `config/prod.json` and configure signing and Firebase platform files. Local configuration files contain deployment settings and should stay outside Git.

```sh
flutter build apk --release --dart-define-from-file=config/prod.json
```

For web, configure `config/web.local.json` from `config/web.example.json` and use `flutter build web --dart-define-from-file=config/web.local.json`.

## Code map

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Startup and platform initialization |
| `lib/app/app_repositories.dart` | Resolve injected repositories and preview implementations |
| `lib/app/app_composition.dart` | Wire feature controllers and manage their lifecycle |
| `lib/core/di/` | Production dependency registration |
| `lib/core/routing/` | Routes, redirects and navigation |
| `lib/core/session/` | Authentication and active workspace scope |
| `lib/core/theme/` | Theme colors, component styles and appearance preferences |
| `lib/core/localization/` | English keys and Arabic translations |
| `lib/features/` | Feature-specific domain, data, application and presentation code |
| `test/` | Unit, widget and architecture checks |
| `scripts/`, `tool/ci/` | Build preparation and release utilities |

A screen calls a cubit/controller, which uses a domain repository interface. The data implementation talks to the API or local storage. UI code depends on interfaces. Session changes rebind feature state so cached data stays scoped to its account and workspace.

### Find common workflows

- Attendance and monthly calendars live in `features/attendance/`. Correction requests and manager approvals live in `features/team_work/`.
- Scheduling and daily exceptions live in `features/fixed_shifts/`. Reports live in `features/reports/`, with separate screen, table sources and totals widgets.
- Chat history, attachments and the persistent outbox live in `features/chat/`. Stream delivers new messages when enabled by the backend; Supabase and REST retain access to earlier history and workspace membership changes.
- Personal tasks and Home Screen widgets live in `features/tasks/`. Widget snapshots contain display data and clear on account/workspace changes.

## Make a change

Start in the feature that owns the behavior. Keep business rules in domain/application code and API parsing in data code. Register new dependencies in `core/di/` and connect lifecycle changes in `app/`. Use shared theme styles and translation keys for new UI.

```sh
flutter analyze
flutter test
```

Managers can review and close completed attendance months from the calendar, reopen them with a reason, and change a completed employee day to present, late, absent or leave. Every decision is audited. Employees can expand a day to inspect recorded time, breaks, lateness deductions and credited overtime.

Architecture tests enforce independent domain code, small UI files, and production libraries reachable from `lib/main.dart`. Remove retired screens and their dedicated dependencies instead of keeping detached implementations. Run the relevant feature tests while developing, then the complete suite before release.

## Release integrations

Push notifications need Firebase configuration and signing.

For iOS task widgets, configure the Runner and TaskWidget App Group entitlements in Xcode. The current shared group is `group.com.example.shiftly`. Keep the group and bundle identifiers aligned when changing signing settings.

Companion projects are **ShiftlyBackend** (NestJS API) and **Shiftly-Admin** (React platform dashboard). Database migrations are deployed from the backend repository before clients that require them.

## Problem reports

Open **Profile → Support and service → Help and problem reports** to submit a report, optionally select one of your tasks or shifts, and attach an image up to 2 MB. Track the status, assigned support person and replies from the same section. Staff replies create a notification that opens the report. Submission and reply IDs make network retries safe; a failed image upload can be retried without creating another report.

This workflow requires the companion backend's administrator/support migration and server-side private image storage configuration. No service-role credentials belong in the app.


## Employee experience

The employee workspace follows the approved Penpot Employee boards, with Home, My Shifts, Tasks, Chat and Profile navigation. My Shifts links to the schedule, attendance history/calendar, leave requests and correction history. Clock-in eligibility, recovery, break allowances and approval rules remain server-authoritative. The employee appearance supports English, Arabic RTL, light/dark mode and larger text.

Run `flutter test test/employee_design_test.dart` for employee UI regressions. Add `--dart-define=EMPLOYEE_PREVIEWS=true` to export actual widget previews into `.artifacts/employee-design/`.

## Stream Chat

The app uses `stream_chat_flutter` 10.7.0 through its chat transport, retaining Shiftly's UI, media previews, local message cache and persistent outbox. Native builds also persist Stream state in a background isolate. Each workspace membership has a separate Stream identity; logout flushes that SDK identity. No Stream secret or extra Flutter define is required.

Deploy the companion backend with `STREAM_CHAT_ENABLED=false` first, then release this client before enabling Stream. The client discovers the provider through `/workspaces/:workspaceId/chat/stream/configuration`. Existing messages remain readable through paginated legacy history; new messages, reactions, pins and attachments use Stream after activation. Do not toggle providers back and forth after accepting new messages, because Stream history remains in Stream.

Backend setup and the signed webhook used by Firebase push notifications are documented in the backend README. Confirm message delivery on two real accounts, reconnect recovery and a background push before enabling the service for everyone. Older clients must update before sending when Stream is enabled.

## My budget

Deploy the budget cycle migration and API first. Set Payday under My budget settings on each device. The cycle beginning 7 January uses the December salary estimate and ends 6 February. A closed payslip never confirms receipt. Enter opening funds separately or copy the previous uncommitted balance. Confirm the actual salary once received. Daily spending uses confirmed funds after expenses and unallocated savings commitments, rounded down to cents.

Select Next salary to plan payments. The payment date selects a cycle automatically, with a funding override for the first payment. An optional deadline takes precedence in the payment calendar. Monthly schedules may continue until stopped within the supported calendar. Enable budget reminders for private local notifications. The calendar projects recorded funds and the next salary only, even for 90 days. Undated legacy expenses stay in their original month.

## Team management

Managers can focus search with Ctrl+F. Team tools load all pages matching the search on demand, allow a saved filter and sort per account and workspace, export CSV, compare attendance or assign a task to up to 50 active people. Cards display elapsed time since clock-in, including breaks, based on the latest refresh. The attendance tab compares calendar days and recorded hours against the previous month. These figures are independent of payroll. Activity shows task creation, attendance events, document expiry alerts and private notes. Deploy the manager_notes backend migration and API before releasing the client. Renewing an invitation invalidates its previous token and requires sharing the new code manually.

## Scoped team management

Active workspace members with operational grants can switch between their existing shell and Manage. Access is rechecked every 45 seconds and on refresh. Each request is authorized on the API. Deploy the leadership API and its migration first. Team insights and batch selection use the visible 30-member page. A batch sends independent operations, so failed employees can be retried separately.

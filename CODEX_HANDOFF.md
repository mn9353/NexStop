# NexStop (Flutter) — Codex Handoff Notes

Last updated: 2026-05-24 (Asia/Kolkata)

This file is the single source of truth for what was implemented in this workspace so far, why it exists, and how the current navigation/architecture is wired. Use it to resume work in a new chat thread.

---

## Goal of this iteration

You provided HTML “design source of truth” for:

1) Splash Screen  
2) Onboarding Flow

Requested deliverables (initial scope):

- Create project structure + dependencies
- Convert Splash Screen to Flutter (Material 3, responsive, smooth animations, animated progress indicator)
- Convert Onboarding to Flutter (PageView, progress indicators, Next/Back/CTA, smooth transitions, pixel-perfect design)
- Wire navigation:
  - Splash → Onboarding
  - Onboarding completion → Permissions

To keep the app flow runnable end-to-end, a first-pass Permissions screen and a Home scaffold were also added (so routes resolve).

---

## Second iteration (screenshots-based UI)

You later attached screenshots and requested **no redesign**, replicating UI for:

1) Home Dashboard  
2) Destination Search  
3) Alarm Configuration  
4) Active Journey Tracking

Splash and Onboarding were explicitly required to remain unchanged.

This iteration added the new feature screens (mock data only) and connected navigation:

`Home → Destination Search → Alarm Configuration → Active Journey Tracking`

State is stored in Riverpod providers (mock values only; no Google Places / no GPS tracking yet).

---

## What was added/changed (files)

### Root

- `pubspec.yaml`
  - Declares app name `nexstop` and adds dependencies:
    - State: `flutter_riverpod`
    - Navigation: `go_router`
    - Local storage: `shared_preferences`
    - Fonts: `google_fonts` (Inter)
    - Permissions: `permission_handler`
    - Location: `geolocator`
    - Notifications: `flutter_local_notifications`
    - Maps: `google_maps_flutter`

- `analysis_options.yaml`
  - Uses `flutter_lints` baseline rules.

### App bootstrap

- `lib/main.dart`
  - Initializes `SharedPreferences` before `runApp`
  - Provides it via Riverpod override to `sharedPreferencesProvider`

- `lib/app.dart`
  - `MaterialApp.router` with:
    - Material 3 enabled
    - `ThemeMode.dark` (design is dark-mode premium)
    - Router from `appRouterProvider`

### Theme

- `lib/core/theme/app_colors.dart`
  - Color constants mapped from your Tailwind config (design HTML).
  - Includes `background`, `surface`, `primary`, `primaryContainer`, `outline`, etc.

- `lib/core/theme/app_theme.dart`
  - Material 3 `ThemeData` + dark `ColorScheme`
  - Inter typography via `google_fonts`

### Storage

- `lib/core/storage/shared_prefs_provider.dart`
  - Riverpod `Provider<SharedPreferences>`
  - Used for onboarding persistence.

### Routing (go_router)

- `lib/core/routing/app_routes.dart`
  - Central route path constants:
    - `/splash`, `/onboarding`, `/permissions`, `/home`
    - `/destination-search`, `/alarm-configuration`, `/active-journey`

- `lib/core/routing/app_router.dart`
  - `GoRouter` with the four routes above.
  - Adds routes for the new screenshot-based screens.
  - Uses `SharedPreferences` to enforce onboarding:
    - If `onboarding_seen` is false, user is redirected to `/onboarding` (except while on `/splash`).

---

## Implemented Screens

### 1) Splash Screen

File:
- `lib/features/splash/presentation/splash_screen.dart`

Design fidelity decisions (based on your HTML):

- Background: deep obsidian (`AppColors.background`)
- Ambient bottom glow:
  - Radial gradient + heavy blur + pulsing opacity/scale
- Center logo stack:
  - Two rotating “technical rings”:
    - Ring A: solid circle (10s rotation)
    - Ring B: dashed circle (20s, opposite direction feel)
  - Glassmorphic plate:
    - Backdrop blur + subtle border
  - Geometric “N”:
    - CustomPaint Path translated from your SVG mask path:
      - `M21 21H17L7 7V21H3V3H7L17 17V3H21V21Z`
    - Linear gradient from `primary` → `primaryContainer`
- Brand text:
  - “NexStop” uses 48px/56px, weight 700, tracking tight (matches Tailwind `display-lg`)
  - Tagline uses uppercase-ish tracking (letterSpacing 3.2) and `outline` color
- Loading indicator:
  - Thin 2px progress track (white 5% opacity)
  - Animated bar (`primaryContainer`) with staged tween: 0→35→70→100 over ~2.4s
  - Caption “INITIALIZING PRECISION ENGINE” with `outlineVariant` and wide tracking

Navigation:
- When progress completes:
  - If `onboarding_seen` is true → goes to `/permissions`
  - Else → goes to `/onboarding`

### 2) Onboarding Flow

File:
- `lib/features/onboarding/presentation/onboarding_screen.dart`

Core behavior:

- `PageView` with 3 slides
- Top progress bars (3 segments) animate active/inactive color
- Bottom controls:
  - Primary CTA:
    - Text is “Get Started” for slides 1–2
    - Text becomes “Go to Dashboard” on slide 3
  - Back button:
    - Hidden/disabled on slide 1
  - Next button:
    - Hidden/disabled on slide 3

Design fidelity:

- Each slide uses:
  - Full-bleed background image (from your HTML URLs)
  - Top-to-bottom overlay gradient to darken lower area
  - Bottom glass panel:
    - Backdrop blur 30
    - Semi-transparent fill and subtle border
  - Badge row: icon + uppercase label with wide tracking
  - Title: 28px/36px, weight 600
  - Description: 14px/20px using `onSurfaceVariant`

Slide-specific effects:

- Slide 2: pulsing geofence circle (center) to mimic your “pulse” map highlight.
- Slide 3: transit mode cards row (TRAIN/BUS/TAXI) with subtle borders.

Completion persistence:

- On final CTA press (slide 3):
  - `SharedPreferences.setBool('onboarding_seen', true)`
  - Navigate to `/permissions`

---

## Added for flow completeness (not part of your HTML)

These were added so routing after onboarding has a real target screen and the app can be run end-to-end.

### 3) Permissions Screen (v1)

File:
- `lib/features/permissions/presentation/permissions_screen.dart`

Requests:
- Notification permission (`Permission.notification`)
- Location “when in use” (`Permission.locationWhenInUse`)
- Background location (`Permission.locationAlways`)
- Also checks location services enabled via `Geolocator.isLocationServiceEnabled()`

UI:
- Explanation cards before requesting permissions
- Per-card “Request” button
- Primary “Grant required permissions” button requests in sequence

Proceed gating:
- Continues to `/home` only when:
  - Notification granted
  - Foreground location granted
  - Background location granted
  - Location services enabled

Note:
- iOS/Android nuances exist for background location and notifications; this screen is a solid baseline, but will likely need platform-specific refinements once `Info.plist` / Android manifest entries are finalized.

### 4) Home Screen (UI scaffold)

File:
- `lib/features/home/presentation/home_screen.dart`

Includes:
- Updated to match the screenshot-based Home Dashboard:
  - Greeting + avatar + current city (“London, UK”) + connectivity icon
  - GPS & Battery status pills
  - Hero destination search card (tap navigates to Destination Search)
  - Recent destinations (mock)
  - “No Active Journey” card (replaces train-related content)
  - Bottom navigation with centered + FAB (reusable widget)

---

## Current navigation flow

- App starts at `/splash`
- Splash auto-navigates:
  - If `onboarding_seen == false` → `/onboarding`
  - Else → `/permissions`
- Onboarding completion sets `onboarding_seen = true` then → `/permissions`
- Permissions “Continue” → `/home` (only after required permissions are granted)
- Home:
  - Tap hero search card → `/destination-search`
- Destination Search:
  - Select a destination → `/alarm-configuration`
- Alarm Configuration:
  - Confirm Alarm → `/active-journey`
- Active Journey:
  - Edit Alarm → `/alarm-configuration`
  - Cancel Trip → clears active journey and returns to `/home`

Route constants live in `lib/core/routing/app_routes.dart`.

---

## How to run (local)

Important: this workspace currently contains Flutter *code files* but may not include the standard Flutter project scaffolding (android/, ios/, etc.).

If this folder is not already a Flutter app:

1) Run `flutter create .`
2) Run `flutter pub get`
3) Run `flutter run`

If `flutter` is not on PATH (observed in this environment), install Flutter SDK and add it to PATH, then re-run the commands above.

---

## Known TODOs / Next steps (from your roadmap)

Planned features to implement next (feature-first clean architecture):

1) `destination_search` using Google Places API:
   - Return `placeName`, `lat`, `lng`
   - Persist recent destinations locally
2) `alarm_configuration`:
   - Presets: 1/2/4/10 km + custom
   - Alert type: sound/vibration/both
3) `journey_tracking`:
   - Continuous distance calc (geolocator)
   - Map view (google_maps_flutter)
   - Transition to alarm trigger when within alert distance
4) `alarm_trigger`:
   - Full-screen emergency UI + loud notification + vibration

---

## Screenshot-based features added (mock only)

### Destination Search

- `lib/features/destination_search/presentation/destination_search_screen.dart`
  - Search field + clear button
  - Current location card
  - Mock transport stops list (filtered by query)
  - Recent searches chips (mock)
  - On selection: sets `selectedDestinationProvider` then navigates to alarm configuration

### Alarm Configuration

- `lib/features/alarm_configuration/presentation/alarm_configuration_screen.dart`
  - Wake-up radius slider (0.5–5.0km, mock)
  - Sound selection list (3 items, selected highlight + check)
  - Vibration toggle + Volume Ramp-up toggle
  - Confirm Alarm button pinned to bottom
  - Stores config in Riverpod and creates a mock `JourneyState` on confirm

### Active Journey Tracking

- `lib/features/journey_tracking/presentation/active_journey_tracking_screen.dart`
  - Mock map-style background
  - Header with location + LIVE badge + status pills
  - Bottom sheet card with:
    - Arriving time, remaining distance
    - Alarm armed pill
    - Progress indicator
    - Edit Alarm + Cancel Trip actions

### Riverpod state used for mock flow

- `lib/shared/models/destination.dart` (model)
- `lib/features/destination_search/application/destination_providers.dart`
  - `selectedDestinationProvider`
  - `recentDestinationsProvider` (mock)
- `lib/features/alarm_configuration/application/alarm_config_state.dart`
- `lib/features/alarm_configuration/application/alarm_config_notifier.dart`
  - `alarmConfigProvider`
- `lib/features/journey_tracking/application/journey_state.dart`
- `lib/features/journey_tracking/application/journey_provider.dart`
  - `activeJourneyProvider`

### Reusable UI widgets for screenshot style

- `lib/shared/widgets/nexstop_bottom_nav.dart` (bottom nav + centered FAB)
- `lib/shared/widgets/status_pill.dart` (Home-style status pills)

---

## Design source of truth used

The implementation matches the provided HTML tokens:

- Color system from Tailwind config:
  - `background: #0F0F0F`
  - `primary: #c1c1ff`
  - `primary-container: #5d5fef`
  - etc.
- Typography approximated using Inter (Google Fonts) and explicit font sizes/weights/letterSpacing values taken from your Tailwind fontSize definitions.
- Animations replicated:
  - splash fade-in-up feel
  - ring rotation
  - glow pulse
  - staged progress bar
  - onboarding pulsing geofence

For the Home/Destination Search/Alarm Config/Active Journey screens, the visual design was replicated from the provided screenshots (layout/spacing/typography/components), using mock data where real integrations were explicitly deferred.

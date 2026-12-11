# NOOP macOS UX redesign — audit (work in progress)

**Checkout:** `~/Projects/noop-redesign`  
**Branch:** `cursor/noop-mac-redesign-4653`  
**Upstream:** [ryanbr/noop](https://github.com/ryanbr/noop) `@ main` (cloned 2026-12-11; app marks **12.1.0** / build **198** staging)  
**Jacob’s live app:** `~/Downloads/NOOP Staging.app` — `com.noopapp.noop.staging`  
**Visual direction:** *Pending Mobbin reference pass* (Oura, WHOOP, Bevel, Apple Fitness, sleep/recovery/HRV/pairing/customisation).

## Prior patch bundle

`noop-patch/mac-ux/` was referenced from an earlier Root agent session but is **not present** in `~/Projects/root` or this clone. When it surfaces, fold in:

- Sidebar: promote Live / Devices
- Today: empty, calibrating, WHOOP 5.0 states
- Live: clearer spare-strap pairing steps

## Design system map (Liquid Metal)

| Layer | Location | Notes |
| --- | --- | --- |
| Palette, surfaces, data ramps | `Packages/StrandDesign/Sources/StrandDesign/Palette.swift` | Titanium & Gold vs Classic chart worlds |
| Typography | `Packages/StrandDesign/Sources/StrandDesign/Typography.swift` | `StrandFont` |
| Motion | `NoopMotion.swift`, `Motion.swift` | Tab crossfade ~240ms in `RootView` |
| Components | `Components.swift`, `StrandCard.swift`, gauges, charts | Locked primitives for screens |
| Domain colour worlds | `DomainTheme.swift` | Charge / Effort / Rest / Stress (Bevel-style) |
| User chrome prefs | `Appearance.swift` | `ChartStyle`, `AccentColor`, `ThemePreset`, card opacity, sky backdrop |
| Liquid Today | `Strand/Liquid/*` | `LiquidTodayView`, sky, vessels, threads |

**Existing personalisation (extend, don’t replace):**

- `ThemePreset` one-tap bundles + granular Settings → Appearance
- `TodayCustomizationSheet` — section order, key metrics, dashboard/hosted cards
- `ChartStyle` / `SleepChartStyle` for data encoding
- `noop.liquidTodayEnabled` — liquid vs classic Today

## macOS shell

| File | Role |
| --- | --- |
| `Strand/App/StrandApp.swift` | `@main`, MenuBarExtra, appearance wiring |
| `Strand/App/ContentView.swift` | Onboarding / gates before `RootView` |
| `Strand/App/RootView.swift` | `NavigationSplitView`, `NavGroup` sidebar (5 sections), search, `SidebarStatus` |
| `Strand/App/NavRouter.swift` | Cross-screen destinations |

### Sidebar destinations (`NavItem` × 27)

| Group | Screens |
| --- | --- |
| **Today** | Today (`TodayView` / `LiquidTodayView`) |
| **Sleep** | Sleep |
| **Body** | Workouts, Live, Health, Stress, Intervals, Breathe |
| **Insights** | Intelligence, What Moves You, Coach, Explore, Compare, Insights, Lab Book, Rhythm, Trends |
| **Data & App** | Devices, NOOP Limitations, Data Sources, Apple Health, Mi Band, Backup & Sync, Fused, Notifications, Automations, Alarms, Power saving, Settings, Test Centre |

## Screen inventory (Mac-relevant `Strand/Screens/`)

Priority surfaces for redesign pass:

1. **Today** — `TodayView.swift`, `LiquidTodayView.swift`, `DashboardCards.swift`, `TodayCustomization*`
2. **Live / pairing** — `LiveView.swift`, `AddDeviceWizard.swift`, `DevicesView.swift`, `HRVSnapshotView.swift`
3. **Sleep** — `SleepView.swift`, sleep charts/cards
4. **Recovery / strain / trends** — `TrendsView.swift`, `MetricExplorerView.swift`, `TrainingLoad*`, gauges in StrandDesign
5. **Settings / appearance** — `SettingsView.swift` (Appearance section ~line 3400+ previews)
6. **Menu bar** — `Strand/MenuBar/`

Full screen count: ~90 Swift files under `Strand/Screens/` (shared with iOS; Mac-specific tweaks use `#if os(macOS)`).

## Build plumbing (verified on Jacob’s Mac)

```bash
cd ~/Projects/noop-redesign
xcodegen generate
xcodebuild -project Strand.xcodeproj -scheme Strand -configuration Debug \
  -destination 'platform=macOS' -derivedDataPath build \
  CODE_SIGN_IDENTITY="-" build
```

**Output:** `build/Build/Products/Debug/NOOP Staging.app`  
**Bundle ID:** `com.noopapp.noop.staging` (matches existing data under `~/Library/Application Support/OpenWhoop/`)

Package for install (does not touch `~/Downloads`):

```bash
./scripts/package-macos-staging.sh
# → ~/Desktop/NOOP-Redesign.zip
```

## Screenshot plan (before / after)

1. **Before:** Capture from Jacob’s `NOOP Staging.app` or Xcode Previews with fixture data (`#Preview` blocks on major screens).
2. **After:** Same routes + preview names; store under `docs/redesign/screenshots/{before,after}/`.
3. Key frames: Today (empty, calibrating, populated), Live (disconnected, pairing, live HR), Sleep night detail, Trends/HRV, Devices wizard, Settings → Appearance.

## Sidebar routing (full matrix)

See `VISUAL_DIRECTION.md` for locked visuals. Detail routing lives in `RootView.detail`; Coach hidden when `noop.coachEnabled` is false.

| Group | Nav → Primary Swift file |
| --- | --- |
| Today | `LiquidTodayView.swift` / `TodayView.swift` |
| Sleep | `SleepView.swift` |
| Body | `WorkoutsView`, `LiveView`, `HealthView`, `StressView`, `IntervalTimerView`, `BreathingView` |
| Insights | `IntelligenceView`, `InsightsHubView`, `CoachView`, `MetricExplorerView`, `CompareView`, `InsightsView`, `LabBookView`, `V5PillarHosts` (Rhythm), `TrendsView` |
| Data & App | `DevicesView`, `AddDeviceWizard`, `SettingsView`, `TodayCustomizationSheet`, `OnboardingWizard`, `MenuBarContent`, … |

Mac-only `NavigationStack` wrappers: Today, Live, Settings (`RootView`).

## Redesign principles (draft — refine with Mobbin)

- Evolve Liquid Metal: liquid scores + sky, not a generic health-app template.
- macOS-native: split view density, materials, keyboard/search, pointer hover on charts.
- Clear hierarchy: one hero metric per screen, supporting cards recede.
- Honest states: WHOOP 5.0 experimental copy, BLE trust, calibrating empty Today.
- Personalisation first-class: theme presets + Jacob-specific accent defaults + dashboard layout.

## Out of scope (this pass)

- BLE / `WhoopProtocol` / store schema changes
- Replacing or deleting installed apps or SQLite under OpenWhoop
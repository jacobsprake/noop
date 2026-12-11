# iOS ↔ macOS (Arken) parity inventory

Bundle id stays **`com.noopapp.noop.staging`**; OpenWhoop data path unchanged.

## WidgetKit

| Surface | iOS (`NOOPiOSWidgets`) | macOS (`ArkenMacWidgets`) | Notes |
|--------|------------------------|---------------------------|--------|
| Glance rings (Charge / Effort / Rest) | `NOOPWidget` — small/medium/large + lock accessories | Not yet ported | Mac menu-bar extra remains the live glance. |
| Live HR Live Activity | `NOOPLiveActivity` | N/A (ActivityKit mobile) | — |
| Coach brief | `CoachBriefWidget` | Planned | Shares App Group text when signed. |
| HR trace | `HeartRateWidget` | Planned | — |
| Stress curve | `StressWidget` | Planned | — |
| Lift session | `LiftLiveActivity` | N/A | — |
| Strap sync | `SyncLiveActivity` | N/A | — |
| **Metric heatmap** | Not on iOS yet | **`MetricHeatmapWidget`** — AppIntent metric picker; medium = this month, large = year | Arken-themed `HeatmapGrid`. |
| Watch complications | `NOOPWatchComplications` | N/A | Separate from home/lock widgets. |

### App Group / ad-hoc signing

- **Signed dev builds:** use `Strand/Resources/Strand.signed.entitlements` and `ArkenMacWidgets/ArkenWidgets.signed.entitlements` (add `com.apple.security.application-groups` for `group.$(BUNDLE_ID_PREFIX).noop.staging`). App publishes `WidgetSnapshot` + `HeatmapWidgetSnapshot` into the group.
- **Ad-hoc `build-install-mac.sh`:** entitlements **omit** App Group so Xcode can build without a team certificate. `UserDefaults(suiteName:)` is nil → widget publish is a no-op; widgets show **placeholder / demo grid** until a signed build is installed.
- **Fallback:** in-app heatmaps always work from the live store; widgets catch up when App Group is provisioned.

## Data visualisations (charts)

Shared `Strand/` screens compile on macOS unless noted. Hover tooltips use `StrandDesign` (`ChartTooltip`, `HeatmapGrid`, `TrendChart`, etc.).

| Area | Component / screen | macOS status |
|------|------------------|--------------|
| Trends hero + small multiples | `TrendsView`, `TrendChart` | Parity; pointer hover on charts. |
| Recovery year strip | `YearHeatStrip` | Parity (recovery-only); superseded for multi-metric by **`HeatmapGrid`**. |
| **Calendar heatmaps** | **`HeatmapGalleryView`** + **`HeatmapGrid`** | **New on Mac** — 8 metrics, 3 ranges, legend + hover. |
| Explore / metric detail | `MetricExplorerView`, `PremiumMetricDetailHero` | Parity. |
| Compare | `CompareView` | Parity; `onContinuousHover` scrub. |
| Sleep hypnogram / stages | `Hypnogram`, `SleepView` | Parity. |
| Stress day curve | `StressView` | Parity. |
| Workouts 13-week calories | `WorkoutsView` Canvas heatmap | Parity; dedicated amber ramp (not yet `HeatmapGrid`). |
| Training load | `TrainingLoadChart` | Parity. |
| Health / Apple Health charts | `HealthView`, `AppleHealthView` | Parity. |
| Insights / Lab Book | `InsightsHubView`, `LabBookView` | Parity (correlation charts). |
| Today liquid dashboard | `LiquidTodayView` | Parity on Mac split view. |

## Heatmap metrics (in-app + widget)

| Metric | Source | Colour scale |
|--------|--------|--------------|
| Sleep hours | `DailyMetric.totalSleepMin` | Rest teal ramp |
| Sleep performance | `sleep_performance` series | Recovery ramp |
| Recovery | `DailyMetric.recovery` | Recovery ramp |
| Strain | `DailyMetric.strain` | Amber effort ramp |
| HRV | `hrv` series | Cyan ramp |
| Resting HR | `DailyMetric.restingHr` | Rose ramp |
| Steps / activity | `steps` series | Amber ramp |
| Journal habits | `journalEntries` (yes per day) | Charge accent binary |

Ranges: **this month** (widget medium), **last 3 months** (13 weeks), **past year** (53 weeks).

## Screenshots

Demo captures: `scripts/capture-redesign-screenshots.sh` → `docs/redesign/screenshots/14-Arken-Heatmaps-Recovery-Year.png` (`--demo-nav heatmaps`).
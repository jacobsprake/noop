# NOOP Mac redesign — locked visual direction (Dec 2025)

Inspiration: 19 Mobbin references (WHOOP, Oura, Bevel, Gentler Streak, Eight Sleep, Pillow, Ultrahuman, MacroFactor, Klarna, Apple Fitness). **Direction only** — no copied branding or assets.

## Principles

| Theme | Implementation |
| --- | --- |
| **Dark-first, light supported** | Existing dynamic `StrandPalette` tokens + `AppearanceMode`; Mac Settings uses tile + swatch pickers. |
| **Metric accent worlds** | Charge/recovery **green**, Effort/strain **blue**, Rest/sleep **purple-blue** via `DomainTheme` + chart ramps. |
| **One hero per screen** | Large ring/vessel/BPM; supporting metrics in quieter cards beside (Mac width). |
| **Typography** | Large rounded numerals; overline/caption labels muted; one plain-language sentence per score. |
| **Charts** | Thin lines, optional **typical range** band + dashed baseline (`TrendChart.typicalRange`). |
| **Depth** | Radial glows, frosted cards, hairline borders — evolved Liquid Metal, not flat grey boxes. |
| **Pairing** | Guided `PairingConnectionHero`; clear connecting → connected states. |
| **Customisation** | Keep `TodayCustomizationSheet`; Mac theme studio; drag/toggle patterns unchanged on iOS. |
| **Empty / calibrating** | `PremiumCalmEmptyState` + existing calibration copy in synthesis/insight cards. |

## Screen mapping

| NOOP surface | Refs | Mac change (this pass) |
| --- | --- | --- |
| Today | 01, 05, 04 | `macHeroCard`: three vessels + `PremiumInsightCard` |
| Live | 07, 08 | `PremiumLiveBackdrop` + larger BPM readout |
| Pairing | 14, 15 | `PairingConnectionHero` in onboarding scan/bonded steps |
| Settings / themes | 17, 18 | `PremiumAppearanceModePicker`, `PremiumThemeSwatchRow` |
| Sidebar | — | Live/Devices quick buttons; Live first in Body group |
| HRV / trends | 11, 12 | `TrendChart.typicalRange` API (wire at call sites next) |
| Customise Today | 16, 17 | Existing sheet; visual polish deferred |

## Bundle & data

- **Bundle id:** `com.noopapp.noop.staging` (unchanged).
- **SQLite:** `~/Library/Application Support/OpenWhoop/` — untouched.

## References on disk

Mobbin stills: `docs/redesign/references/` (copied from agent assets when present).
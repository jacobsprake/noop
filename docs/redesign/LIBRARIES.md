# Library & resource pass (NOOP Mac redesign)

Native SwiftUI app — React/CSS/JS libraries are **ported as visual patterns**, not embedded runtimes. Direct integrations are limited to assets and SPM where licensing and platform support allow.

| Resource | How we used it |
|----------|----------------|
| **Fontshare** | Style reference for pairing **Plus Jakarta Sans** (display/hero) with **DM Sans** (UI body). |
| **Fontsource** | Same families bundled from Fontsource CDN (OFL). See `Packages/StrandDesign/Sources/StrandDesign/Resources/Fonts/` and `BundledTypography.swift`. SF remains for standard AppKit controls where it reads better. |
| **Bunny Fonts** | Alternate CDN path only; shipped files are Fontsource builds under OFL. |
| **Lucide** | ISC — four template SVGs in `Strand/Resources/Assets.xcassets/Lucide/`; `LucideIconView` with SF Symbol fallback. |
| **Iconify** | Not bundled wholesale; Lucide subset covers pairing/sync/health glyphs at consistent 2px stroke. |
| **LottieFiles** | Mood board; bundled JSON lives under `Resources/Lottie/` (airbnb sample animations; LottieFiles CDN blocked in CI). Wired via **lottie-ios** SPM in `NoopLottieView` (pairing, empty, success, sync). Respects Reduce Motion. |
| **lottie-ios** | SPM dependency on `StrandDesign` (`Package.swift`). |
| **Magic UI** | Native ports: `premiumBorderBeam`, `premiumShimmer`, `premiumGlowCard` in `PremiumEffects.swift`. |
| **Cult UI / Motion Primitives / componentry.dev / Uiverse / HyperUI / HeroUI / shadcn/ui** | Inspiration for bento-style heroes, calm cards, and segmented appearance tiles — rebuilt in `MacPremiumComponents.swift` with SwiftUI materials and springs. |
| **Motion.dev / react-spring / GSAP / anime.js / Theatre.js** | Timing references only; motion uses `StrandMotion`, spring curves, and existing `ChargeSyncIndicator` choreography (unchanged). |
| **CSS Gradient** | `PremiumMeshBackground` (MeshGradient on macOS 15+ with linear multi-stop fallback). |
| **Pattern Monster** | `PremiumDotPattern` subtle canvas texture behind metric heroes and empty states. |
| **Shape Divider** | `PremiumWaveDivider` shape for section breaks (available for screens; sleep hypnogram uses bespoke paths). |
| **Refero Styles / Variant / Swishy** | Palettes and card hierarchy referenced in `docs/redesign/VISUAL_DIRECTION.md` and warm `CanvasTone`. |
| **Spline** | **Skipped.** `SplineRuntime` adds a 3D scene graph and Metal weight ill-suited to a menu-bar-adjacent fitness client on macOS 13; liquid gauges already carry the hero moment. |
| **Reduce Motion** | Lottie replaced by static SF/Lucide; border beam and shimmer disabled in modifiers. |

## Build artifacts

- Install / zip: `scripts/build-install-mac.sh` → `/Applications/Arken.app` + `~/Desktop/Arken.zip` (Release). Debug zip only: `scripts/package-macos-staging.sh`.
- Screenshots: `scripts/capture-redesign-screenshots.sh` builds Debug **Arken**, launches with `--demo-redesign` (isolated DB under the app sandbox at `Application Support/RedesignDemo`, never the production OpenWhoop tree), captures the main window with `CGWindowListCreateImage`, then quits. Output: Desktop and `docs/redesign/screenshots/` (10 PNGs incl. warm-light Today).
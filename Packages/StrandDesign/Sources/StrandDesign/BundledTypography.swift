import SwiftUI
import CoreText

// MARK: - Bundled typography (Fontsource / OFL)
//
// Plus Jakarta Sans + DM Sans. Registered once per process; gated by `isEnabled` so previews/tests
// can opt out.

public enum StrandBundledTypography {
    /// When false, `StrandFont` stays on SF Rounded (legacy).
    public private(set) static var isEnabled = false
    private static var didRegister = false

    public static let displayFamily = "Plus Jakarta Sans"
    public static let textFamily = "DM Sans"

    /// Call from each app root (`StrandApp.init` / iOS equivalent) before first UI frame.
    public static func install() {
        guard !didRegister else { return }
        didRegister = true
        let urls = Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: "Fonts")
            ?? Bundle.module.urls(forResourcesWithExtension: "ttf", subdirectory: nil)
            ?? []
        for url in urls {
            var error: Unmanaged<CFError>?
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
        }
        isEnabled = !urls.isEmpty
    }

    public static func displayFont(size: CGFloat, weight: Font.Weight = .bold) -> Font {
        Font.custom(displayFamily, size: size).weight(weight).monospacedDigit()
    }

    public static func textFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom(textFamily, size: size).weight(weight)
    }

    public static func textFont(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        Font.custom(textFamily, size: stylePointSize(style), relativeTo: style).weight(weight)
    }

    private static func stylePointSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline: return 17
        case .body: return 15
        case .callout: return 14
        case .subheadline: return 13
        case .footnote: return 11
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 15
        }
    }
}
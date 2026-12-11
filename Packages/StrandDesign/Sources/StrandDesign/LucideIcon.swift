import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

// MARK: - Lucide (ISC) — template strokes in SwiftUI
//
// Vectors live in the Strand app asset catalog under `Lucide/`; SF Symbols used as fallback.

public enum LucideIcon: String, CaseIterable, Sendable {
    case bluetooth
    case heartPulse
    case refreshCw
    case check

    public var systemFallback: String {
        switch self {
        case .bluetooth: return "antenna.radiowaves.left.and.right"
        case .heartPulse: return "waveform.path.ecg"
        case .refreshCw: return "arrow.triangle.2.circlepath"
        case .check: return "checkmark"
        }
    }
}

public struct LucideIconView: View {
    public var icon: LucideIcon
    public var size: CGFloat
    public var color: Color

    public init(_ icon: LucideIcon, size: CGFloat = 20, color: Color = StrandPalette.textSecondary) {
        self.icon = icon
        self.size = size
        self.color = color
    }

    public var body: some View {
        Group {
            if let custom = bundledImage {
                custom
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
            } else {
                Image(systemName: icon.systemFallback)
                    .font(.system(size: size * 0.85, weight: .medium))
            }
        }
        .foregroundStyle(color)
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var bundledImage: Image? {
        let candidates = ["Lucide/\(icon.rawValue)", icon.rawValue]
        for candidate in candidates {
            #if canImport(AppKit)
            if NSImage(named: NSImage.Name(candidate)) != nil { return Image(candidate) }
            #elseif canImport(UIKit)
            if UIImage(named: candidate) != nil { return Image(candidate) }
            #endif
        }
        return nil
    }
}
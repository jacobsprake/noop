import SwiftUI
import StrandDesign
#if os(macOS)
import AppKit
#endif

/// In-app logo: Arken app icon on staging macOS, engraved BrandMark elsewhere.
struct ProductMark: View {
    var size: CGFloat = 44

    var body: some View {
        #if os(macOS)
        if ProjectInfo.isArkenMacBuild {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.224, style: .continuous))
                .shadow(color: StrandPalette.chargeGlow.opacity(0.2), radius: size * 0.08, y: size * 0.04)
        } else {
            BrandMark(size: size)
        }
        #else
        BrandMark(size: size)
        #endif
    }
}
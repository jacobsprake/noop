#if os(macOS) || os(iOS)
import SwiftUI
import Lottie

// MARK: - LottieFiles-backed moments (lottie-ios)
//
// Small bundled JSON animations for pairing, sync, success, and empty states. Hidden when Reduce Motion is on.

public enum NoopLottieAsset: String, Sendable {
    case connecting = "noop-connecting"
    case success = "noop-success"
    case empty = "noop-empty"
    case sync = "noop-sync"

    func animation(bundle: Bundle = .module) -> LottieAnimation? {
        if let url = bundle.url(forResource: rawValue, withExtension: "json", subdirectory: "Lottie")
            ?? bundle.url(forResource: rawValue, withExtension: "json") {
            return LottieAnimation.filepath(url.path)
        }
        return LottieAnimation.named(rawValue, bundle: bundle)
    }
}

public struct NoopLottieView: View {
    public var asset: NoopLottieAsset
    public var loopMode: LottieLoopMode
    public var speed: CGFloat
    public var size: CGSize

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(_ asset: NoopLottieAsset,
                loopMode: LottieLoopMode = .loop,
                speed: CGFloat = 1,
                size: CGSize = CGSize(width: 120, height: 120)) {
        self.asset = asset
        self.loopMode = loopMode
        self.speed = speed
        self.size = size
    }

    public var body: some View {
        Group {
            if reduceMotion {
                Image(systemName: fallbackSymbol)
                    .font(.system(size: min(size.width, size.height) * 0.35, weight: .medium))
                    .foregroundStyle(StrandPalette.accent)
                    .frame(width: size.width, height: size.height)
            } else if let animation = asset.animation() {
                LottieView(animation: animation)
                    .playing(loopMode: loopMode)
                    .animationSpeed(Double(speed))
                    .frame(width: size.width, height: size.height)
            } else {
                ProgressView()
                    .frame(width: size.width, height: size.height)
            }
        }
        .accessibilityHidden(true)
    }

    private var fallbackSymbol: String {
        switch asset {
        case .connecting: return "antenna.radiowaves.left.and.right"
        case .success: return "checkmark.circle.fill"
        case .empty: return "sparkles"
        case .sync: return "arrow.triangle.2.circlepath"
        }
    }
}

#endif
import SwiftUI

/// Full-bleed diagonal clay canvas background transitioning smoothly between
/// warm oatmeal-cream (Day) and velvety cocoa-plum (Night).
public struct ClayCanvasBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    public init() {}

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        LinearGradient(
            colors: [palette.canvasTop, palette.canvasBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

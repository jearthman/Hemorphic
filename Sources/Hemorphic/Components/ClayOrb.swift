import SwiftUI

/// Sculpted 3D matte clay orb for circular hero controls, microphones, and floating action triggers.
public struct ClayOrb: View {
    @Environment(\.colorScheme) private var colorScheme
    public let color: Color?
    public let tone: ClayTone?
    public let systemImage: String
    public let size: CGFloat

    public init(
        color: Color,
        systemImage: String,
        size: CGFloat = ClayTokens.Size.orbMd
    ) {
        self.color = color
        self.tone = nil
        self.systemImage = systemImage
        self.size = size
    }

    public init(
        tone: ClayTone,
        systemImage: String,
        size: CGFloat = ClayTokens.Size.orbMd
    ) {
        self.color = nil
        self.tone = tone
        self.systemImage = systemImage
        self.size = size
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let resolvedColor = color ?? palette.accent(for: tone ?? .peach)
        let mat = palette.accentMaterial(color: resolvedColor)

        ZStack {
            ClayShapeSurface(
                shape: Circle(),
                material: mat,
                elevation: size >= 70 ? .hero : .pill
            )
            .frame(width: size, height: size)

            Image(systemName: systemImage)
                .font(.system(size: size * 0.36, weight: .bold))
                .foregroundStyle(.white)
                .shadow(color: Color.black.opacity(0.16), radius: 2, x: 0, y: 1)
        }
    }
}

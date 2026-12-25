import SwiftUI

/// Pillowy 3D matte clay squircle medallion for category and feature icons.
public struct ClayIconMedallion: View {
    @Environment(\.colorScheme) private var colorScheme
    public let fill: Color?
    public let iconColor: Color?
    public let tone: ClayTone?
    public let systemImage: String
    public let size: CGFloat
    public let cornerRadius: CGFloat

    public init(
        fill: Color,
        iconColor: Color,
        systemImage: String,
        size: CGFloat = ClayTokens.Size.medallionMd,
        cornerRadius: CGFloat = ClayTokens.Radius.medallion
    ) {
        self.fill = fill
        self.iconColor = iconColor
        self.tone = nil
        self.systemImage = systemImage
        self.size = size
        self.cornerRadius = cornerRadius
    }

    public init(
        tone: ClayTone,
        systemImage: String,
        size: CGFloat = ClayTokens.Size.medallionMd,
        cornerRadius: CGFloat = ClayTokens.Radius.medallion
    ) {
        self.fill = nil
        self.iconColor = nil
        self.tone = tone
        self.systemImage = systemImage
        self.size = size
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let resolvedFill = fill ?? palette.badgeFill(for: tone ?? .sand)
        let resolvedIcon = iconColor ?? palette.accent(for: tone ?? .sand)
        let mat = palette.medallionMaterial(fill: resolvedFill)

        ZStack {
            ClayShapeSurface(
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
                material: mat,
                elevation: .pill
            )
            .frame(width: size, height: size)

            Image(systemName: systemImage)
                .font(.system(size: size * 0.40, weight: .semibold))
                .foregroundStyle(resolvedIcon)
        }
    }
}

import SwiftUI

/// Eyebrow-labeled clay card section generalized from Settings & Detail views.
public struct ClaySectionCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    public let title: String
    public let tone: ClayTone
    public let cornerRadius: CGFloat
    public let elevation: ClayElevation
    public let content: Content

    public init(
        _ title: String,
        tone: ClayTone = .neutral,
        cornerRadius: CGFloat = ClayTokens.Radius.card,
        elevation: ClayElevation = .card,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.tone = tone
        self.cornerRadius = cornerRadius
        self.elevation = elevation
        self.content = content()
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(ClayTypography.eyebrow())
                .tracking(ClayTokens.Typography.eyebrowTracking)
                .foregroundStyle(palette.inkSecondary)
                .padding(.leading, 6)

            content
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .clayCard(tone: tone, cornerRadius: cornerRadius, elevation: elevation)
        }
    }
}

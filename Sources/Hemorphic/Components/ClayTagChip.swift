import SwiftUI

/// Compact pastel clay tag chip supporting display-only and removable (`onRemove`) modes.
public struct ClayTagChip: View {
    @Environment(\.colorScheme) private var colorScheme
    public let label: String
    public let tone: ClayTone
    public let raised: Bool
    public let onRemove: (() -> Void)?

    public init(
        _ label: String,
        tone: ClayTone = .sage,
        raised: Bool = true,
        onRemove: (() -> Void)? = nil
    ) {
        self.label = label
        self.tone = tone
        self.raised = raised
        self.onRemove = onRemove
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let badge = palette.badgeFill(for: tone)
        let accent = palette.accent(for: tone)

        let chipContent = HStack(spacing: 6) {
            Text(label)
                .font(ClayTypography.caption(weight: 700))
                .lineLimit(1)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                }
                .accessibilityLabel("Remove \(label)")
            }
        }
        .foregroundStyle(tone == .neutral ? palette.inkSecondary : accent)
        .padding(.horizontal, 12)
        .padding(.vertical, 7)

        if raised {
            chipContent
                .clayPill(material: palette.badgeMaterial(fill: badge, accent: accent))
        } else {
            chipContent
                .background(badge, in: Capsule())
        }
    }
}

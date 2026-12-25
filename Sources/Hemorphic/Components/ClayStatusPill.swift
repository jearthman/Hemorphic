import SwiftUI

/// Compact clay status indicator pill with a semantic status dot,
/// generalized from GutLog's header status pill.
public struct ClayStatusPill: View {
    @Environment(\.colorScheme) private var colorScheme
    public let text: String
    public let status: ClayStatusTone
    public let action: (() -> Void)?

    public init(
        _ text: String,
        status: ClayStatusTone = .success,
        action: (() -> Void)? = nil
    ) {
        self.text = text
        self.status = status
        self.action = action
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let label = HStack(spacing: 6) {
            Circle()
                .fill(palette.statusColor(for: status))
                .frame(width: ClayTokens.Size.statusDot, height: ClayTokens.Size.statusDot)

            Text(text)
                .font(ClayTypography.caption(weight: 600))
                .foregroundStyle(palette.inkSecondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .clayPill()

        if let action {
            Button(action: action) {
                label
            }
            .buttonStyle(ClayPressButtonStyle())
        } else {
            label
        }
    }
}

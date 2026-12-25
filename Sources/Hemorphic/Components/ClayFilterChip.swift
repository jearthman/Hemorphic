import SwiftUI

/// Interactive pillowed clay filter pill that switches cleanly between neutral clay
/// and saturated pastel accent clay when selected.
///
/// Tip: When placing `ClayFilterChip` inside a horizontal `ScrollView`, apply
/// `.scrollClipDisabled()` so floating clay shadows never clip along scroll edges.
public struct ClayFilterChip: View {
    @Environment(\.colorScheme) private var colorScheme
    public let title: String
    public let isSelected: Bool
    public let tone: ClayTone?
    public let selectedColor: Color?
    public let selectedInk: Color?
    public let action: () -> Void

    public init(
        title: String,
        isSelected: Bool,
        tone: ClayTone = .sage,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isSelected = isSelected
        self.tone = tone
        self.selectedColor = nil
        self.selectedInk = nil
        self.action = action
    }

    public init(
        title: String,
        isSelected: Bool,
        selectedColor: Color,
        selectedInk: Color = .white,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isSelected = isSelected
        self.tone = nil
        self.selectedColor = selectedColor
        self.selectedInk = selectedInk
        self.action = action
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let activeFill = selectedColor ?? palette.accent(for: tone ?? .sage)
        let activeInk: Color = {
            if let selectedInk { return selectedInk }
            if tone == .neutral { return palette.canvasTop }
            return .white
        }()

        let material: ClayMaterial = isSelected
            ? palette.accentMaterial(color: activeFill)
            : palette.neutralMaterial

        Button(action: action) {
            Text(title)
                .font(ClayTypography.footnote(weight: 700))
                .foregroundStyle(isSelected ? activeInk : palette.inkSecondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .clayPill(material: material)
        }
        .buttonStyle(ClayPressButtonStyle())
    }
}

import SwiftUI

/// Discrete numeric clay tile selector (e.g., 1–5 intensity or 1–7 rating scales),
/// generalized from GutLog's `SeveritySelector` and `BristolScaleSelector`.
public struct ClayScaleSelector: View {
    @Environment(\.colorScheme) private var colorScheme
    public let title: String
    public let range: ClosedRange<Int>
    @Binding public var selection: Int?
    public let tone: ClayTone
    public let placeholder: String
    public let valueLabel: ((Int) -> String)?

    public init(
        title: String,
        range: ClosedRange<Int> = 1...5,
        selection: Binding<Int?>,
        tone: ClayTone = .sage,
        placeholder: String = "Optional",
        valueLabel: ((Int) -> String)? = nil
    ) {
        self.title = title
        self.range = range
        self._selection = selection
        self.tone = tone
        self.placeholder = placeholder
        self.valueLabel = valueLabel
    }

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)
        let accent = palette.accent(for: tone)
        let count = range.upperBound - range.lowerBound + 1
        let tileRadius: CGFloat = count > 5 ? ClayTokens.Radius.tile : ClayTokens.Radius.selector
        let tileSpacing: CGFloat = count > 5 ? 7 : 10

        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(ClayTypography.caption(weight: 700))
                    .foregroundStyle(palette.inkSecondary)

                Spacer()

                if let selection {
                    let formatted = valueLabel?(selection) ?? "\(selection)/\(range.upperBound)"
                    Text(formatted)
                        .font(ClayTypography.caption(weight: 700))
                        .foregroundStyle(accent)
                } else {
                    Text(placeholder)
                        .font(ClayTypography.caption(weight: 500))
                        .foregroundStyle(palette.inkTertiary)
                }
            }

            HStack(spacing: tileSpacing) {
                ForEach(Array(range), id: \.self) { value in
                    let active = selection == value
                    Button {
                        withAnimation(
                            .spring(
                                response: ClayTokens.Motion.selectionSpringResponse,
                                dampingFraction: ClayTokens.Motion.selectionSpringDamping
                            )
                        ) {
                            selection = active ? nil : value
                        }
                    } label: {
                        Text("\(value)")
                            .font(ClayTypography.subheadline(weight: 700))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, count > 5 ? 11 : 12)
                            .foregroundStyle(active ? .white : palette.inkPrimary)
                            .clayCard(
                                material: active ? palette.accentMaterial(color: accent) : palette.neutralMaterial,
                                cornerRadius: tileRadius,
                                elevation: .pill
                            )
                    }
                    .buttonStyle(ClayPressButtonStyle())
                }
            }
        }
    }
}

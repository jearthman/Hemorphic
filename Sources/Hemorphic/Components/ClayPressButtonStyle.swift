import SwiftUI

/// Tactile squishy clay press physics with subtle scale compression and downward settle.
public struct ClayPressButtonStyle: ButtonStyle {
    public let pressScale: CGFloat
    public let pressOffsetY: CGFloat

    public init(
        pressScale: CGFloat = ClayTokens.Motion.pressScale,
        pressOffsetY: CGFloat = ClayTokens.Motion.pressOffsetY
    ) {
        self.pressScale = pressScale
        self.pressOffsetY = pressOffsetY
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressScale : 1.0)
            .offset(y: configuration.isPressed ? pressOffsetY : 0)
            .animation(
                .spring(
                    response: ClayTokens.Motion.pressSpringResponse,
                    dampingFraction: ClayTokens.Motion.pressSpringDamping
                ),
                value: configuration.isPressed
            )
    }
}

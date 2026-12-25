import SwiftUI

public struct ClayCardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let material: ClayMaterial?
    public let tone: ClayTone?
    public let cornerRadius: CGFloat
    public let elevation: ClayElevation

    public init(
        material: ClayMaterial? = nil,
        tone: ClayTone? = nil,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card
    ) {
        self.material = material
        self.tone = tone
        self.cornerRadius = cornerRadius
        self.elevation = elevation
    }

    public func body(content: Content) -> some View {
        let palette = ClayPalette(scheme: colorScheme)
        let resolved = material ?? palette.material(for: tone ?? .neutral)
        content.background {
            ClayShapeSurface(
                shape: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous),
                material: resolved,
                elevation: elevation
            )
        }
    }
}

public struct ClayCard3DModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let material: ClayMaterial?
    public let tone: ClayTone?
    public let cornerRadius: CGFloat
    public let elevation: ClayElevation
    public let lighting: Clay3DLighting?

    public init(
        material: ClayMaterial? = nil,
        tone: ClayTone? = nil,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card,
        lighting: Clay3DLighting? = nil
    ) {
        self.material = material
        self.tone = tone
        self.cornerRadius = cornerRadius
        self.elevation = elevation
        self.lighting = lighting
    }

    public func body(content: Content) -> some View {
        let palette = ClayPalette(scheme: colorScheme)
        let resolved = material ?? palette.material(for: tone ?? .neutral)
        content.background {
            ClaySurface3D(
                material: resolved,
                cornerRadius: cornerRadius,
                elevation: elevation,
                lighting: lighting,
                isInset: false
            )
        }
    }
}

public struct ClayPillModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let material: ClayMaterial?
    public let tone: ClayTone?

    public init(material: ClayMaterial? = nil, tone: ClayTone? = nil) {
        self.material = material
        self.tone = tone
    }

    public func body(content: Content) -> some View {
        let palette = ClayPalette(scheme: colorScheme)
        let resolved = material ?? palette.material(for: tone ?? .neutral)
        content.background {
            ClayShapeSurface(
                shape: Capsule(),
                material: resolved,
                elevation: .pill
            )
        }
    }
}

/// Recessed matte clay well for text inputs, tag fields, and audio waveform troughs.
/// Inverted inner-shadow polarity: dark shadow along top-left rim, catch-light along bottom-right.
public struct ClayInsetModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let cornerRadius: CGFloat

    public init(cornerRadius: CGFloat = ClayTokens.Radius.inset) {
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        let palette = ClayPalette(scheme: colorScheme)
        content.background {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(
                    palette.surfaceInset
                        .shadow(
                            .inner(
                                color: palette.insetTopRimShadow,
                                radius: ClayTokens.Elevation.insetTopRimRadius,
                                x: ClayTokens.Elevation.insetTopRimOffset.width,
                                y: ClayTokens.Elevation.insetTopRimOffset.height
                            )
                        )
                        .shadow(
                            .inner(
                                color: palette.insetBottomCatchLight,
                                radius: ClayTokens.Elevation.insetBottomLightRadius,
                                x: ClayTokens.Elevation.insetBottomLightOffset.width,
                                y: ClayTokens.Elevation.insetBottomLightOffset.height
                            )
                        )
                )
        }
    }
}

/// Tier 2 Blood-powered concave 3D SDF cavity well modifier.
public struct ClayInset3DModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    public let cornerRadius: CGFloat
    public let lighting: Clay3DLighting?

    public init(cornerRadius: CGFloat = ClayTokens.Radius.inset, lighting: Clay3DLighting? = nil) {
        self.cornerRadius = cornerRadius
        self.lighting = lighting
    }

    public func body(content: Content) -> some View {
        let palette = ClayPalette(scheme: colorScheme)
        let mat = ClayMaterial(
            fill: palette.surfaceInset,
            innerLight: palette.insetBottomCatchLight,
            innerShade: palette.insetTopRimShadow,
            ambientShadow: .clear,
            contactShadow: .clear
        )
        content.background {
            ClaySurface3D(
                material: mat,
                cornerRadius: cornerRadius,
                elevation: .card,
                lighting: lighting,
                isInset: true
            )
        }
    }
}

/// Connects a root view hierarchy to `TimeOfDayThemeManager` with smooth Day/Night transitions
/// and automatic foreground refresh.
public struct ClayThemeModifier: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    public let manager: TimeOfDayThemeManager
    public let mode: ClayThemeMode

    public init(manager: TimeOfDayThemeManager, mode: ClayThemeMode = .autoTime) {
        ClayTypography.registerFonts()
        self.manager = manager
        self.mode = mode
    }

    public func body(content: Content) -> some View {
        let activeScheme = manager.effectiveColorScheme(for: mode)
        content
            .environment(manager)
            .preferredColorScheme(activeScheme)
            .animation(.easeInOut(duration: ClayTokens.Motion.themeTransitionDuration), value: activeScheme)
            .task {
                manager.refreshNow()
                manager.startMonitoring()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    manager.refreshNow()
                }
            }
    }
}

public extension View {
    func clayCard(
        material: ClayMaterial? = nil,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card
    ) -> some View {
        modifier(ClayCardModifier(material: material, cornerRadius: cornerRadius, elevation: elevation))
    }

    func clayCard(
        tone: ClayTone,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card
    ) -> some View {
        modifier(ClayCardModifier(tone: tone, cornerRadius: cornerRadius, elevation: elevation))
    }

    func clayCard(
        accentColor: Color,
        scheme: ColorScheme,
        cornerRadius: CGFloat = ClayTokens.Radius.cta,
        elevation: ClayElevation = .hero
    ) -> some View {
        let mat = ClayPalette(scheme: scheme).accentMaterial(color: accentColor)
        return modifier(ClayCardModifier(material: mat, cornerRadius: cornerRadius, elevation: elevation))
    }

    /// Opt-in Tier 2 physically-lit 3D SDF clay card powered by Blood's generated Metal shader.
    func clayCard3D(
        tone: ClayTone = .neutral,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card,
        lighting: Clay3DLighting? = nil
    ) -> some View {
        modifier(ClayCard3DModifier(tone: tone, cornerRadius: cornerRadius, elevation: elevation, lighting: lighting))
    }

    /// Opt-in Tier 2 physically-lit 3D SDF clay card with a custom `ClayMaterial`.
    func clayCard3D(
        material: ClayMaterial,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card,
        lighting: Clay3DLighting? = nil
    ) -> some View {
        modifier(ClayCard3DModifier(material: material, cornerRadius: cornerRadius, elevation: elevation, lighting: lighting))
    }

    func clayPill(material: ClayMaterial? = nil) -> some View {
        modifier(ClayPillModifier(material: material))
    }

    func clayPill(tone: ClayTone) -> some View {
        modifier(ClayPillModifier(tone: tone))
    }

    func clayInset(cornerRadius: CGFloat = ClayTokens.Radius.inset) -> some View {
        modifier(ClayInsetModifier(cornerRadius: cornerRadius))
    }

    /// Opt-in Tier 2 physically-lit concave 3D SDF clay well powered by Blood's generated Metal shader.
    func clayInset3D(
        cornerRadius: CGFloat = ClayTokens.Radius.inset,
        lighting: Clay3DLighting? = nil
    ) -> some View {
        modifier(ClayInset3DModifier(cornerRadius: cornerRadius, lighting: lighting))
    }

    func clayTheme(manager: TimeOfDayThemeManager, mode: ClayThemeMode = .autoTime) -> some View {
        modifier(ClayThemeModifier(manager: manager, mode: mode))
    }
}

import SwiftUI

/// Pastel Claymorphism palette resolving warm oatmeal-cream Day tones
/// and rich, desaturated cocoa-plum Night tones (never pure `#000000`).
public struct ClayPalette: Sendable {
    public let scheme: ColorScheme

    public init(scheme: ColorScheme) {
        self.scheme = scheme
    }

    public var isDark: Bool { scheme == .dark }

    // MARK: - Canvas & Base Surfaces

    public var canvasTop: Color {
        isDark ? ClayTokens.Colors.Night.canvasTop : ClayTokens.Colors.Day.canvasTop
    }

    public var canvasBottom: Color {
        isDark ? ClayTokens.Colors.Night.canvasBottom : ClayTokens.Colors.Day.canvasBottom
    }

    public var surface: Color {
        isDark ? ClayTokens.Colors.Night.surface : ClayTokens.Colors.Day.surface
    }

    public var surfaceInset: Color {
        isDark ? ClayTokens.Colors.Night.surfaceInset : ClayTokens.Colors.Day.surfaceInset
    }

    // MARK: - Ink Hierarchy

    public var inkPrimary: Color {
        isDark ? ClayTokens.Colors.Night.inkPrimary : ClayTokens.Colors.Day.inkPrimary
    }

    public var inkSecondary: Color {
        isDark ? ClayTokens.Colors.Night.inkSecondary : ClayTokens.Colors.Day.inkSecondary
    }

    public var inkTertiary: Color {
        isDark ? ClayTokens.Colors.Night.inkTertiary : ClayTokens.Colors.Day.inkTertiary
    }

    public var destructiveAccent: Color {
        accent(for: .coral)
    }

    // MARK: - Inset Cavity Optics

    public var insetTopRimShadow: Color {
        isDark ? ClayTokens.Materials.Night.insetTopRimShadow : ClayTokens.Materials.Day.insetTopRimShadow
    }

    public var insetBottomCatchLight: Color {
        isDark ? ClayTokens.Materials.Night.insetBottomCatchLight : ClayTokens.Materials.Day.insetBottomCatchLight
    }

    // MARK: - Named Clay Materials

    public var neutralMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.neutral : ClayTokens.Materials.Day.neutral
    }

    public var sandMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.sand : ClayTokens.Materials.Day.sand
    }

    public var peachMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.peach : ClayTokens.Materials.Day.peach
    }

    public var sageMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.sage : ClayTokens.Materials.Day.sage
    }

    public var lavenderMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.lavender : ClayTokens.Materials.Day.lavender
    }

    public var coralMaterial: ClayMaterial {
        isDark ? ClayTokens.Materials.Night.coral : ClayTokens.Materials.Day.coral
    }

    /// Resolves the 5-layer matte clay material for any semantic pastel `ClayTone`.
    public func material(for tone: ClayTone) -> ClayMaterial {
        switch tone {
        case .neutral: neutralMaterial
        case .sand: sandMaterial
        case .peach: peachMaterial
        case .sage: sageMaterial
        case .lavender: lavenderMaterial
        case .coral: coralMaterial
        }
    }

    /// Resolves the badge / medallion fill color for any semantic pastel `ClayTone`.
    public func badgeFill(for tone: ClayTone) -> Color {
        switch tone {
        case .neutral: surfaceInset
        case .sand: isDark ? ClayTokens.Colors.Night.sand.badge : ClayTokens.Colors.Day.sand.badge
        case .peach: isDark ? ClayTokens.Colors.Night.peach.badge : ClayTokens.Colors.Day.peach.badge
        case .sage: isDark ? ClayTokens.Colors.Night.sage.badge : ClayTokens.Colors.Day.sage.badge
        case .lavender: isDark ? ClayTokens.Colors.Night.lavender.badge : ClayTokens.Colors.Day.lavender.badge
        case .coral: isDark ? ClayTokens.Colors.Night.coral.badge : ClayTokens.Colors.Day.coral.badge
        }
    }

    /// Resolves the vibrant matte pastel accent color for icons, active chips, orbs, and primary CTAs.
    public func accent(for tone: ClayTone) -> Color {
        switch tone {
        case .neutral: inkPrimary
        case .sand: isDark ? ClayTokens.Colors.Night.sand.accent : ClayTokens.Colors.Day.sand.accent
        case .peach: isDark ? ClayTokens.Colors.Night.peach.accent : ClayTokens.Colors.Day.peach.accent
        case .sage: isDark ? ClayTokens.Colors.Night.sage.accent : ClayTokens.Colors.Day.sage.accent
        case .lavender: isDark ? ClayTokens.Colors.Night.lavender.accent : ClayTokens.Colors.Day.lavender.accent
        case .coral: isDark ? ClayTokens.Colors.Night.coral.accent : ClayTokens.Colors.Day.coral.accent
        }
    }

    /// Resolves a semantic indicator dot color for `ClayStatusPill`.
    public func statusColor(for status: ClayStatusTone) -> Color {
        switch status {
        case .success: isDark ? ClayTokens.Colors.Night.Status.success : ClayTokens.Colors.Day.Status.success
        case .info: isDark ? ClayTokens.Colors.Night.Status.info : ClayTokens.Colors.Day.Status.info
        case .warning: isDark ? ClayTokens.Colors.Night.Status.warning : ClayTokens.Colors.Day.Status.warning
        case .error: isDark ? ClayTokens.Colors.Night.Status.error : ClayTokens.Colors.Day.Status.error
        case .idle: isDark ? ClayTokens.Colors.Night.Status.idle : ClayTokens.Colors.Day.Status.idle
        }
    }

    /// Saturated matte pastel clay material for active pills, CTA buttons, and sculpted orbs.
    public func accentMaterial(color: Color) -> ClayMaterial {
        ClayMaterial(
            fill: color,
            innerLight: Color.white.opacity(isDark ? 0.34 : 0.55),
            innerShade: Color.black.opacity(isDark ? 0.36 : 0.24),
            ambientShadow: color.opacity(isDark ? 0.36 : 0.38),
            contactShadow: Color.black.opacity(isDark ? 0.26 : 0.12)
        )
    }

    /// Soft pastel clay material for raised tag chips and tinted badges.
    public func badgeMaterial(fill: Color, accent: Color) -> ClayMaterial {
        ClayMaterial(
            fill: fill,
            innerLight: Color.white.opacity(isDark ? 0.16 : 0.75),
            innerShade: Color.black.opacity(isDark ? 0.38 : 0.12),
            ambientShadow: accent.opacity(0.18),
            contactShadow: Color.black.opacity(0.08)
        )
    }

    /// Subtle pillowed clay material tuned for icon medallions.
    public func medallionMaterial(fill: Color) -> ClayMaterial {
        ClayMaterial(
            fill: fill,
            innerLight: Color.white.opacity(isDark ? 0.18 : 0.78),
            innerShade: Color.black.opacity(isDark ? 0.44 : 0.14),
            ambientShadow: Color.black.opacity(isDark ? 0.25 : 0.08),
            contactShadow: Color.black.opacity(isDark ? 0.18 : 0.05)
        )
    }
}

import SwiftUI

/// Optical parameters for a single matte pastel clay body:
/// flat matte base + dual native inner shadows (top-left light, bottom-right curvature)
/// + dual floating drop shadows (hue-tinted ambient float + tight contact lift).
public struct ClayMaterial: Sendable, Equatable {
    public let fill: Color
    public let innerLight: Color
    public let innerShade: Color
    public let ambientShadow: Color
    public let contactShadow: Color

    public init(
        fill: Color,
        innerLight: Color,
        innerShade: Color,
        ambientShadow: Color,
        contactShadow: Color
    ) {
        self.fill = fill
        self.innerLight = innerLight
        self.innerShade = innerShade
        self.ambientShadow = ambientShadow
        self.contactShadow = contactShadow
    }
}

/// Elevation tiers controlling 3D pillow inflation and floating shadow spread.
public enum ClayElevation: String, CaseIterable, Sendable {
    /// Hero capture cards & primary CTAs: pronounced 3D puffiness and float.
    case hero
    /// Standard content cards, settings sections, and list rows.
    case card
    /// Filter chips, status pills, small tags, medallions, and selector tiles.
    case pill

    public var metrics: ClayTokens.ElevationMetrics {
        switch self {
        case .hero: ClayTokens.Elevation.hero
        case .card: ClayTokens.Elevation.card
        case .pill: ClayTokens.Elevation.pill
        }
    }

    public var innerLightRadius: CGFloat { metrics.innerLightRadius }
    public var innerLightOffset: CGSize { metrics.innerLightOffset }
    public var innerShadeRadius: CGFloat { metrics.innerShadeRadius }
    public var innerShadeOffset: CGSize { metrics.innerShadeOffset }
    public var ambientRadius: CGFloat { metrics.ambientRadius }
    public var ambientY: CGFloat { metrics.ambientY }
    public var contactRadius: CGFloat { metrics.contactRadius }
    public var contactY: CGFloat { metrics.contactY }

    public var pbrBevelDepth: Float {
        switch self {
        case .hero: ClayTokens.PBR.bevelDepthHero
        case .card: ClayTokens.PBR.bevelDepthCard
        case .pill: ClayTokens.PBR.bevelDepthPill
        }
    }
}

/// Generalized semantic pastel clay ramps extracted from GutLog's claymorphism aesthetic.
public enum ClayTone: String, CaseIterable, Codable, Identifiable, Sendable {
    /// Cream (Day) / Velvet plum-charcoal (Night) neutral clay.
    case neutral
    /// Warm butter-cream (Day) / Roasted cocoa-sand (Night).
    case sand
    /// Soft peach-cream (Day) / Warm terracotta-cocoa (Night).
    case peach
    /// Soft mint-cream (Day) / Cozy eucalyptus (Night).
    case sage
    /// Soft lavender-cream (Day) / Twilight lavender (Night).
    case lavender
    /// Soft blush-coral (Day) / Muted rose-cocoa (Night) for alerts & destructive highlights.
    case coral

    public var id: String { rawValue }
}

/// Semantic indicator dot tones for compact status pills.
public enum ClayStatusTone: String, CaseIterable, Codable, Identifiable, Sendable {
    case success
    case info
    case warning
    case error
    case idle

    public var id: String { rawValue }
}

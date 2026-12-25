import Foundation
import SwiftUI

/// Physical lighting and stoneware surface configuration for Tier 2 Blood-generated 3D SDF clay.
public struct Clay3DLighting: Sendable, Equatable {
    /// Horizontal light angle in radians (screen space: `-2.356` ≈ top-left overhead).
    public var azimuthRadians: Float
    /// Vertical light elevation in radians above the surface plane.
    public var elevationRadians: Float
    /// Matte stoneware roughness `[0..1]`.
    public var roughness: Float
    /// Subsurface rim warmth `[0..1]`.
    public var subsurface: Float
    /// Ceramic micro-grain intensity `[0..0.1]`.
    public var grainStrength: Float
    /// Optional bevel depth override as fraction of shortest edge `[0.05..0.48]`.
    public var bevelDepth: Float?

    public init(
        azimuthRadians: Float,
        elevationRadians: Float,
        roughness: Float = ClayTokens.PBR.roughness,
        subsurface: Float = ClayTokens.PBR.subsurface,
        grainStrength: Float = ClayTokens.PBR.grainStrength,
        bevelDepth: Float? = nil
    ) {
        self.azimuthRadians = azimuthRadians
        self.elevationRadians = elevationRadians
        self.roughness = roughness
        self.subsurface = subsurface
        self.grainStrength = grainStrength
        self.bevelDepth = bevelDepth
    }

    /// Default calibrated overhead lighting for Day or Night schemes.
    public static func standard(for scheme: ColorScheme) -> Clay3DLighting {
        if scheme == .dark {
            return Clay3DLighting(
                azimuthRadians: -2.2689,
                elevationRadians: ClayTokens.PBR.nightLightElevationDeg * .pi / 180.0
            )
        } else {
            return Clay3DLighting(
                azimuthRadians: -2.3562,
                elevationRadians: ClayTokens.PBR.dayLightElevationDeg * .pi / 180.0
            )
        }
    }
}

/// Tier 2 Sculpted 3D Clay: renders a rounded-box pillow surface lit by Hemorphic's
/// Blood-verified Metal `[[ stitchable ]]` 3D SDF shader (`ClaySurface3D.metal`) when a compiled
/// `default.metallib` is present in `shaderBundle` (or via an explicit `shaderLibrary`), and
/// gracefully falls back to a directional multi-layer optical dome renderer when running without
/// a compiled Metal library (such as headless SwiftPM test environments).
public struct ClaySurface3D: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.self) private var environment

    public let material: ClayMaterial
    public let cornerRadius: CGFloat
    public let elevation: ClayElevation
    public let lighting: Clay3DLighting?
    public let isInset: Bool
    public let shaderBundle: Bundle?

    /// Returns the URL of the bundled Blood-generated SwiftUI Metal shader source.
    public static var bundledMetalSourceURL: URL? {
        Bundle.module.url(forResource: "ClaySurface3D", withExtension: "metal")
    }

    /// Returns true if the given bundle contains a compiled `default.metallib`.
    public static func hasCompiledMetalLibrary(in bundle: Bundle = .main) -> Bool {
        bundle.url(forResource: "default", withExtension: "metallib") != nil
    }

    public init(
        material: ClayMaterial,
        cornerRadius: CGFloat = ClayTokens.Radius.cardLarge,
        elevation: ClayElevation = .card,
        lighting: Clay3DLighting? = nil,
        isInset: Bool = false,
        shaderBundle: Bundle? = nil
    ) {
        self.material = material
        self.cornerRadius = cornerRadius
        self.elevation = elevation
        self.lighting = lighting
        self.isInset = isInset
        self.shaderBundle = shaderBundle
    }

    public var body: some View {
        let resolvedLight = lighting ?? .standard(for: colorScheme)
        let resolvedBundle = resolvedShaderBundle()

        if let resolvedBundle {
            metalRenderedBody(light: resolvedLight, bundle: resolvedBundle)
        } else {
            directionalFallbackBody(light: resolvedLight)
        }
    }

    private func resolvedShaderBundle() -> Bundle? {
        if let shaderBundle, Self.hasCompiledMetalLibrary(in: shaderBundle) {
            return shaderBundle
        }
        if Self.hasCompiledMetalLibrary(in: .module) {
            return .module
        }
        if Self.hasCompiledMetalLibrary(in: .main) {
            return .main
        }
        return nil
    }

    @ViewBuilder
    private func metalRenderedBody(light: Clay3DLighting, bundle: Bundle) -> some View {
        let resolvedColor = material.fill.resolve(in: environment)
        let bevel = light.bevelDepth ?? elevation.pbrBevelDepth
        let isDarkFlag: Float = colorScheme == .dark ? 1.0 : 0.0
        let insetFlag: Float = isInset ? 1.0 : 0.0

        GeometryReader { proxy in
            let size = proxy.size
            let clampedRadius = min(cornerRadius, min(size.width, size.height) * 0.5)

            let shader = ShaderLibrary.bundle(bundle).hemorphicClaySurface(
                .float2(Float(size.width), Float(size.height)),
                .float4(
                    Float(resolvedColor.red),
                    Float(resolvedColor.green),
                    Float(resolvedColor.blue),
                    Float(resolvedColor.opacity)
                ),
                .float(Float(clampedRadius)),
                .float(bevel),
                .float(insetFlag),
                .float(light.azimuthRadians),
                .float(light.elevationRadians),
                .float(light.roughness),
                .float(light.subsurface),
                .float(light.grainStrength),
                .float(isDarkFlag)
            )

            Rectangle()
                .fill(material.fill)
                .colorEffect(shader)
                .shadow(
                    color: isInset ? .clear : material.ambientShadow,
                    radius: isInset ? 0 : elevation.ambientRadius,
                    x: 0,
                    y: isInset ? 0 : elevation.ambientY
                )
                .shadow(
                    color: isInset ? .clear : material.contactShadow,
                    radius: isInset ? 0 : elevation.contactRadius,
                    x: 0,
                    y: isInset ? 0 : elevation.contactY
                )
        }
    }

    @ViewBuilder
    private func directionalFallbackBody(light: Clay3DLighting) -> some View {
        // Compute light-vector offsets so interactive azimuth/elevation changes stay alive
        // even when compiled `default.metallib` is not bundled.
        let lx = CGFloat(cos(light.azimuthRadians))
        let ly = CGFloat(sin(light.azimuthRadians))
        let polarity: CGFloat = isInset ? -1.0 : 1.0
        let magLight = hypot(elevation.innerLightOffset.width, elevation.innerLightOffset.height)
        let magShade = hypot(elevation.innerShadeOffset.width, elevation.innerShadeOffset.height)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        let lightStart = UnitPoint(x: 0.5 + lx * 0.45, y: 0.5 + ly * 0.45)
        let lightEnd = UnitPoint(x: 0.5 - lx * 0.45, y: 0.5 - ly * 0.45)

        ZStack {
            shape
                .fill(
                    material.fill
                        .shadow(
                            .inner(
                                color: isInset ? material.innerShade : material.innerLight,
                                radius: elevation.innerLightRadius * 1.15,
                                x: -lx * magLight * polarity,
                                y: -ly * magLight * polarity
                            )
                        )
                        .shadow(
                            .inner(
                                color: isInset ? material.innerLight : material.innerShade,
                                radius: elevation.innerShadeRadius * 1.15,
                                x: lx * magShade * polarity,
                                y: ly * magShade * polarity
                            )
                        )
                )

            // Subtle directional dome sheen + subsurface rim tint
            shape
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.08 : 0.24),
                            Color.clear,
                            Color.black.opacity(colorScheme == .dark ? 0.14 : 0.05)
                        ],
                        startPoint: isInset ? lightEnd : lightStart,
                        endPoint: isInset ? lightStart : lightEnd
                    )
                )
                .allowsHitTesting(false)
        }
        .shadow(
            color: isInset ? .clear : material.ambientShadow,
            radius: isInset ? 0 : elevation.ambientRadius,
            x: isInset ? 0 : -lx * elevation.ambientY * 0.35,
            y: isInset ? 0 : elevation.ambientY
        )
        .shadow(
            color: isInset ? .clear : material.contactShadow,
            radius: isInset ? 0 : elevation.contactRadius,
            x: 0,
            y: isInset ? 0 : elevation.contactY
        )
    }
}

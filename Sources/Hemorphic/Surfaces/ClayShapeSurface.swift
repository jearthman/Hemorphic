import SwiftUI

/// Tier 1 Classic Clay: renders a matte 3D clay body using SwiftUI's native chained
/// `.shadow(.inner(...))` for inflated volume plus dual outer shadows for soft floating elevation.
public struct ClayShapeSurface<S: InsettableShape>: View {
    public let shape: S
    public let material: ClayMaterial
    public let elevation: ClayElevation

    public init(shape: S, material: ClayMaterial, elevation: ClayElevation) {
        self.shape = shape
        self.material = material
        self.elevation = elevation
    }

    public var body: some View {
        shape
            .fill(
                material.fill
                    // Top-left inner light: mimics overhead illumination hitting the curved upper lip
                    .shadow(
                        .inner(
                            color: material.innerLight,
                            radius: elevation.innerLightRadius,
                            x: elevation.innerLightOffset.width,
                            y: elevation.innerLightOffset.height
                        )
                    )
                    // Bottom-right inner shade: creates rounded matte 3D volume
                    .shadow(
                        .inner(
                            color: material.innerShade,
                            radius: elevation.innerShadeRadius,
                            x: elevation.innerShadeOffset.width,
                            y: elevation.innerShadeOffset.height
                        )
                    )
            )
            // Ambient diffused outer float shadow
            .shadow(
                color: material.ambientShadow,
                radius: elevation.ambientRadius,
                x: 0,
                y: elevation.ambientY
            )
            // Tight grounding contact shadow
            .shadow(
                color: material.contactShadow,
                radius: elevation.contactRadius,
                x: 0,
                y: elevation.contactY
            )
    }
}

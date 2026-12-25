import SwiftUI

/// Interactive gallery showcasing Hemorphic's Day/Night palettes, Tier 1 classic clay,
/// Tier 2 Blood-generated 3D SDF Metal clay, medallions, orbs, recessed inset wells,
/// chips, scale selectors, and flow-wrapped tag clouds.
public struct HemorphicGalleryView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTone: ClayTone = .peach
    @State private var intensity: Int? = 3
    @State private var noteText = "Warm oatmeal-cream clay in Day mode, velvety cocoa-plum at Night."
    @State private var tags = ["pastel", "claymorphism", "blood-3d", "stoneware", "tactile"]
    @State private var use3DShader = true

    public init() {}

    public var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        ZStack {
            ClayCanvasBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: colorScheme == .dark ? "moon.stars.fill" : "sun.max.fill")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(palette.accent(for: .sand))
                                Text(colorScheme == .dark ? "NIGHT · VELVET COCOA" : "DAY · OATMEAL CREAM")
                                    .font(.caption.weight(.bold))
                                    .tracking(ClayTokens.Typography.eyebrowTracking)
                                    .foregroundStyle(palette.inkSecondary)
                            }
                            Spacer()
                            ClayStatusPill("3D Shader Ready", status: .success)
                        }

                        Text("Hemorphic")
                            .font(.system(size: ClayTokens.Typography.displaySize, weight: .bold, design: .rounded))
                            .foregroundStyle(palette.inkPrimary)
                    }

                    // Tone Filter Bar
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(ClayTone.allCases) { tone in
                                ClayFilterChip(
                                    title: tone.rawValue.capitalized,
                                    isSelected: selectedTone == tone,
                                    tone: tone
                                ) {
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
                                        selectedTone = tone
                                    }
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .scrollClipDisabled()

                    // Hero Card (Tier 1 vs Tier 2 3D toggle)
                    HStack(spacing: 16) {
                        ClayIconMedallion(tone: selectedTone, systemImage: "cube.transparent.fill")

                        VStack(alignment: .leading, spacing: 4) {
                            Text(use3DShader ? "Tier 2 · Blood 3D SDF Clay" : "Tier 1 · Classic Dual-Shadow Clay")
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundStyle(palette.inkPrimary)
                            Text("Oren–Nayar matte diffuse, subsurface rim warmth & stoneware micro-grain.")
                                .font(.footnote)
                                .foregroundStyle(palette.inkSecondary)
                        }

                        Spacer()
                    }
                    .padding(18)
                    .modifier(HeroSurfaceToggle(use3D: use3DShader, tone: selectedTone))

                    // Controls Section
                    ClaySectionCard("Surface & Lighting") {
                        VStack(alignment: .leading, spacing: 14) {
                            Toggle(isOn: $use3DShader) {
                                Text("Blood 3D SDF Metal Shader")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(palette.inkPrimary)
                            }
                            .tint(palette.accent(for: selectedTone))

                            Divider().opacity(0.35)

                            ClayScaleSelector(
                                title: "Tactile Scale",
                                range: 1...5,
                                selection: $intensity,
                                tone: selectedTone
                            )
                        }
                    }

                    // Recessed Inset Well
                    VStack(alignment: .leading, spacing: 8) {
                        Text("RECESSED INSET WELL")
                            .font(.caption.weight(.bold))
                            .tracking(ClayTokens.Typography.eyebrowTracking)
                            .foregroundStyle(palette.inkSecondary)
                            .padding(.leading, 6)

                        Text(noteText)
                            .font(.subheadline)
                            .foregroundStyle(palette.inkPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(16)
                            .clayInset(cornerRadius: ClayTokens.Radius.cardCompact)
                    }

                    // FlowLayout Tags + Orbs
                    ClaySectionCard("Orbs & FlowLayout Tags") {
                        VStack(alignment: .leading, spacing: 16) {
                            HStack(spacing: 16) {
                                ClayOrb(tone: .peach, systemImage: "mic.fill", size: 52)
                                ClayOrb(tone: .sage, systemImage: "sparkles", size: 52)
                                ClayOrb(tone: .lavender, systemImage: "waveform", size: 52)
                                ClayOrb(tone: .coral, systemImage: "flame.fill", size: 52)
                            }

                            FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                                ForEach(tags, id: \.self) { tag in
                                    ClayTagChip(tag, tone: selectedTone) {
                                        tags.removeAll { $0 == tag }
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(20)
            }
            .scrollClipDisabled()
        }
    }
}

private struct HeroSurfaceToggle: ViewModifier {
    let use3D: Bool
    let tone: ClayTone

    func body(content: Content) -> some View {
        if use3D {
            content.clayCard3D(tone: tone, cornerRadius: ClayTokens.Radius.hero, elevation: .hero)
        } else {
            content.clayCard(tone: tone, cornerRadius: ClayTokens.Radius.hero, elevation: .hero)
        }
    }
}

#Preview("Hemorphic Day (Cream Light)") {
    HemorphicGalleryView()
        .preferredColorScheme(.light)
}

#Preview("Hemorphic Night (Cocoa Dark)") {
    HemorphicGalleryView()
        .preferredColorScheme(.dark)
}

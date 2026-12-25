#if os(macOS)
import AppKit
#endif
import SwiftUI
import Hemorphic

@main
struct HemorphicPlaygroundApp: App {
    @State private var themeManager = TimeOfDayThemeManager()
    @State private var themeMode: ClayThemeMode = .light

    init() {
        #if os(macOS)
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
        #endif
    }

    var body: some Scene {
        WindowGroup("Hemorphic Design System Playground") {
            PlaygroundRootView(themeMode: $themeMode)
                .clayTheme(manager: themeManager, mode: themeMode)
                .frame(minWidth: 920, minHeight: 680)
        }
        .defaultSize(width: 1080, height: 780)
    }
}

private enum PlaygroundTab: String, CaseIterable, Identifiable {
    case showcase = "Showcase"
    case lighting3D = "3D Lighting Lab"
    case components = "Components"
    case tokens = "Tokens"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .showcase: "sparkles.rectangle.stack.fill"
        case .lighting3D: "cube.transparent.fill"
        case .components: "square.grid.2x2.fill"
        case .tokens: "paintpalette.fill"
        }
    }
}

private struct PlaygroundRootView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(TimeOfDayThemeManager.self) private var themeManager
    @Binding var themeMode: ClayThemeMode

    @State private var activeTab: PlaygroundTab = .showcase

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        ZStack {
            ClayCanvasBackground()

            VStack(spacing: 0) {
                topBar(palette: palette)
                    .padding(.horizontal, 24)
                    .padding(.top, 18)
                    .padding(.bottom, 12)

                ScrollView {
                    Group {
                        switch activeTab {
                        case .showcase:
                            ShowcaseTabView()
                        case .lighting3D:
                            Lighting3DLabView()
                        case .components:
                            ComponentsTabView()
                        case .tokens:
                            TokensTabView()
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                    .padding(.bottom, 36)
                }
                .scrollClipDisabled()
            }
        }
    }

    private func topBar(palette: ClayPalette) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: colorScheme == .dark ? "moon.stars.fill" : "sun.max.fill")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(palette.accent(for: .sand))
                        Text(themeMode == .autoTime ? themeManager.scheduleSummary.uppercased() : (colorScheme == .dark ? "NIGHT · VELVETY COCOA-PLUM" : "DAY · WARM OATMEAL-CREAM"))
                            .font(ClayTypography.eyebrow())
                            .tracking(ClayTokens.Typography.eyebrowTracking)
                            .foregroundStyle(palette.inkSecondary)
                    }

                    Text("Hemorphic Playground")
                        .font(ClayTypography.pageTitle(size: 31))
                        .foregroundStyle(palette.inkPrimary)
                }

                Spacer()

                HStack(spacing: 8) {
                    ForEach(ClayThemeMode.allCases) { mode in
                        ClayFilterChip(
                            title: shortLabel(for: mode),
                            isSelected: themeMode == mode,
                            tone: mode == .light ? .sand : (mode == .dark ? .lavender : .sage)
                        ) {
                            withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
                                themeMode = mode
                            }
                        }
                    }
                }
            }

            HStack(spacing: 10) {
                ForEach(PlaygroundTab.allCases) { tab in
                    let selected = activeTab == tab
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
                            activeTab = tab
                        }
                    } label: {
                        Label(tab.rawValue, systemImage: tab.icon)
                            .font(ClayTypography.footnote(weight: 700))
                            .foregroundStyle(selected ? palette.canvasTop : palette.inkSecondary)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 9)
                            .clayPill(
                                material: selected
                                    ? palette.accentMaterial(color: palette.inkPrimary)
                                    : palette.neutralMaterial
                            )
                    }
                    .buttonStyle(ClayPressButtonStyle())
                }

                Spacer()

                ClayStatusPill(
                    ClaySurface3D.hasCompiledMetalLibrary() ? "Metal Shader Active" : "Directional 3D Dome",
                    status: .success
                )
            }
        }
    }

    private func shortLabel(for mode: ClayThemeMode) -> String {
        switch mode {
        case .autoTime: "Auto Time"
        case .light: "Day"
        case .dark: "Night"
        }
    }
}

// MARK: - 1. Showcase Tab

private struct ShowcaseTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var activeTone: ClayTone = .peach
    @State private var severity: Int? = 3
    @State private var bristol: Int? = 4
    @State private var note = "Warm oatmeal-cream clay by day, cozy cocoa-plum by night. Try tapping cards, toggling tones, or editing inside this recessed well."
    @State private var tags = ["pastel", "claymorphism", "oatmeal-cream", "cocoa-plum", "swiftui", "blood-3d"]
    @State private var newTag = ""
    @State private var pressCount = 0

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        VStack(alignment: .leading, spacing: 24) {
            // Three hero cards matching GutLog's tactile home screen
            HStack(spacing: 18) {
                heroCard(tone: .peach, title: "Peach Terracotta", subtitle: "Warm primary capture card", icon: "sun.max.fill", palette: palette)
                heroCard(tone: .sage, title: "Sage Eucalyptus", subtitle: "Calm wellness & status card", icon: "waveform.path.ecg", palette: palette)
                heroCard(tone: .lavender, title: "Twilight Lavender", subtitle: "Evening reflection card", icon: "moon.stars.fill", palette: palette)
            }

            HStack(alignment: .top, spacing: 20) {
                // Left column: Recessed note composer + scale selectors
                VStack(alignment: .leading, spacing: 20) {
                    ClaySectionCard("Recessed Inset Well & Scales") {
                        VStack(alignment: .leading, spacing: 18) {
                            TextEditor(text: $note)
                                .font(ClayTypography.body(size: 15, weight: 400))
                                .foregroundStyle(palette.inkPrimary)
                                .frame(height: 92)
                                .scrollContentBackground(.hidden)
                                .padding(12)
                                .clayInset(cornerRadius: ClayTokens.Radius.cardCompact)

                            ClayScaleSelector(
                                title: "Intensity Scale (1–5)",
                                range: 1...5,
                                selection: $severity,
                                tone: activeTone
                            )

                            ClayScaleSelector(
                                title: "Extended Scale (1–7)",
                                range: 1...7,
                                selection: $bristol,
                                tone: .lavender,
                                valueLabel: { "Type \($0)" }
                            )
                        }
                    }
                }
                .frame(maxWidth: .infinity)

                // Right column: Interactive Tone Picker + Orbs + Tag Cloud
                VStack(alignment: .leading, spacing: 20) {
                    ClaySectionCard("Orbs, Press Physics & FlowLayout", tone: .sand) {
                        VStack(alignment: .leading, spacing: 18) {
                            HStack(spacing: 16) {
                                ForEach([ClayTone.peach, .sage, .lavender, .coral], id: \.self) { tone in
                                    Button {
                                        activeTone = tone
                                        pressCount += 1
                                    } label: {
                                        ClayOrb(tone: tone, systemImage: iconFor(tone), size: 54)
                                    }
                                    .buttonStyle(ClayPressButtonStyle())
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(pressCount)")
                                        .font(ClayTypography.mono(size: 22, weight: 700))
                                        .foregroundStyle(palette.inkPrimary)
                                    Text("squish taps")
                                        .font(ClayTypography.caption(weight: 500))
                                        .foregroundStyle(palette.inkSecondary)
                                }
                            }

                            Divider().opacity(0.35)

                            FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                                ForEach(tags, id: \.self) { tag in
                                    ClayTagChip(tag, tone: activeTone) {
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.72)) {
                                            tags.removeAll { $0 == tag }
                                        }
                                    }
                                }
                            }

                            HStack(spacing: 8) {
                                TextField("Add tag and press Return…", text: $newTag)
                                    .textFieldStyle(.plain)
                                    .font(.subheadline)
                                    .foregroundStyle(palette.inkPrimary)
                                    .onSubmit(addTag)

                                Button("Add", action: addTag)
                                    .buttonStyle(.plain)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(palette.accent(for: activeTone))
                                    .disabled(newTag.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .clayInset(cornerRadius: 16)
                        }
                    }

                    // Primary Accent CTA button
                    Button {
                        pressCount += 1
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "hand.tap.fill")
                            Text("Test Primary Accent Clay CTA")
                                .font(ClayTypography.headline(size: 17))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .clayCard(
                            accentColor: palette.accent(for: activeTone),
                            scheme: colorScheme,
                            cornerRadius: ClayTokens.Radius.cta,
                            elevation: .hero
                        )
                    }
                    .buttonStyle(ClayPressButtonStyle())
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func heroCard(tone: ClayTone, title: String, subtitle: String, icon: String, palette: ClayPalette) -> some View {
        Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.74)) {
                activeTone = tone
                pressCount += 1
            }
        } label: {
            HStack(spacing: 14) {
                ClayIconMedallion(tone: tone, systemImage: icon, size: 50, cornerRadius: 16)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(ClayTypography.headline(size: 17))
                        .foregroundStyle(palette.inkPrimary)
                    Text(subtitle)
                        .font(ClayTypography.caption(weight: 500))
                        .foregroundStyle(palette.inkSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .clayCard(tone: tone, cornerRadius: ClayTokens.Radius.hero, elevation: .hero)
        }
        .buttonStyle(ClayPressButtonStyle())
    }

    private func iconFor(_ tone: ClayTone) -> String {
        switch tone {
        case .peach: "mic.fill"
        case .sage: "sparkles"
        case .lavender: "waveform"
        case .coral: "heart.fill"
        default: "circle.fill"
        }
    }

    private func addTag() {
        let cleaned = newTag.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !cleaned.isEmpty, !tags.contains(cleaned) else {
            newTag = ""
            return
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.72)) {
            tags.append(cleaned)
        }
        newTag = ""
    }
}

// MARK: - 2. 3D Lighting Lab Tab

private struct Lighting3DLabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedTone: ClayTone = .peach
    @State private var elevation: ClayElevation = .hero
    @State private var azimuthDeg: Double = -135
    @State private var elevationDeg: Double = 52
    @State private var cornerRadius: Double = 30
    @State private var bevelDepth: Double = 0.24
    @State private var roughness: Double = 0.72
    @State private var subsurface: Double = 0.26
    @State private var grain: Double = 0.022

    private var customLighting: Clay3DLighting {
        Clay3DLighting(
            azimuthRadians: Float(azimuthDeg * .pi / 180.0),
            elevationRadians: Float(elevationDeg * .pi / 180.0),
            roughness: Float(roughness),
            subsurface: Float(subsurface),
            grainStrength: Float(grain),
            bevelDepth: Float(bevelDepth)
        )
    }

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        VStack(alignment: .leading, spacing: 22) {
            // Tone selector row
            HStack(spacing: 10) {
                ForEach(ClayTone.allCases) { tone in
                    ClayFilterChip(
                        title: tone.rawValue.capitalized,
                        isSelected: selectedTone == tone,
                        tone: tone
                    ) {
                        selectedTone = tone
                    }
                }
                Spacer()
                ForEach(ClayElevation.allCases, id: \.self) { tier in
                    ClayFilterChip(
                        title: tier.rawValue.capitalized,
                        isSelected: elevation == tier,
                        tone: .neutral
                    ) {
                        elevation = tier
                    }
                }
            }

            // Side-by-side Tier 1 vs Tier 2 comparison
            HStack(spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("TIER 1 · CLASSIC DUAL-INNER-SHADOW CLAY")
                        .font(.caption.weight(.bold))
                        .tracking(ClayTokens.Typography.eyebrowTracking)
                        .foregroundStyle(palette.inkSecondary)

                    VStack(spacing: 12) {
                        ClayIconMedallion(tone: selectedTone, systemImage: "square.stack.3d.up.fill", size: 58, cornerRadius: 20)
                        Text("Classic Clay")
                            .font(ClayTypography.title3())
                            .foregroundStyle(palette.inkPrimary)
                        Text("Native SwiftUI .shadow(.inner) + dual outer float")
                            .font(ClayTypography.caption(weight: 500))
                            .foregroundStyle(palette.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 190)
                    .padding(20)
                    .clayCard(tone: selectedTone, cornerRadius: cornerRadius, elevation: elevation)
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("TIER 2 · BLOOD 3D SDF LIGHTING CLAY")
                        .font(.caption.weight(.bold))
                        .tracking(ClayTokens.Typography.eyebrowTracking)
                        .foregroundStyle(palette.inkSecondary)

                    VStack(spacing: 12) {
                        ClayIconMedallion(tone: selectedTone, systemImage: "cube.transparent.fill", size: 58, cornerRadius: 20)
                        Text("Sculpted 3D Clay")
                            .font(ClayTypography.title3())
                            .foregroundStyle(palette.inkPrimary)
                        Text("Drag the light pad below to orbit key light")
                            .font(ClayTypography.caption(weight: 500))
                            .foregroundStyle(palette.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 190)
                    .padding(20)
                    .clayCard3D(
                        tone: selectedTone,
                        cornerRadius: cornerRadius,
                        elevation: elevation,
                        lighting: customLighting
                    )
                }
            }

            // Inset 3D comparison + interactive controls
            HStack(alignment: .top, spacing: 22) {
                ClaySectionCard("Interactive Light Orbit Pad") {
                    VStack(spacing: 12) {
                        GeometryReader { proxy in
                            let w = proxy.size.width
                            let h = proxy.size.height
                            let rad = azimuthDeg * .pi / 180.0
                            let r = (1.0 - (elevationDeg - 15.0) / 70.0) * min(w, h) * 0.42
                            let dotX = w * 0.5 + CGFloat(cos(rad)) * CGFloat(r)
                            let dotY = h * 0.5 + CGFloat(sin(rad)) * CGFloat(r)

                            ZStack {
                                Circle()
                                    .stroke(palette.inkTertiary.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                    .padding(18)

                                ClayOrb(tone: .sand, systemImage: "sun.max.fill", size: 32)
                                    .position(x: dotX, y: dotY)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        let dx = value.location.x - w * 0.5
                                        let dy = value.location.y - h * 0.5
                                        azimuthDeg = atan2(dy, dx) * 180.0 / .pi
                                        let dist = min(1.0, hypot(dx, dy) / (min(w, h) * 0.45))
                                        elevationDeg = max(15, min(85, 85 - dist * 70))
                                    }
                            )
                        }
                        .frame(height: 170)
                        .clayInset3D(cornerRadius: 20, lighting: customLighting)

                        Text("Azimuth \(Int(azimuthDeg))° · Elevation \(Int(elevationDeg))°")
                            .font(ClayTypography.mono(size: 12, weight: 600))
                            .foregroundStyle(palette.inkSecondary)
                    }
                }
                .frame(width: 280)

                ClaySectionCard("PBR & Geometry Sliders") {
                    VStack(spacing: 12) {
                        sliderRow("Corner Radius", value: $cornerRadius, range: 12...48, format: "%.0f pt", palette: palette)
                        sliderRow("Bevel Depth", value: $bevelDepth, range: 0.08...0.45, format: "%.2f", palette: palette)
                        sliderRow("Matte Roughness", value: $roughness, range: 0.25...0.95, format: "%.2f", palette: palette)
                        sliderRow("Subsurface Warmth", value: $subsurface, range: 0.0...0.65, format: "%.2f", palette: palette)
                        sliderRow("Micro-Grain", value: $grain, range: 0.0...0.06, format: "%.3f", palette: palette)
                    }
                }
            }
        }
    }

    private func sliderRow(_ label: String, value: Binding<Double>, range: ClosedRange<Double>, format: String, palette: ClayPalette) -> some View {
        HStack(spacing: 14) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.inkSecondary)
                .frame(width: 120, alignment: .leading)
            Slider(value: value, in: range)
                .tint(palette.accent(for: selectedTone))
            Text(String(format: format, value.wrappedValue))
                .font(.caption.monospacedDigit())
                .foregroundStyle(palette.inkPrimary)
                .frame(width: 48, alignment: .trailing)
        }
    }
}

// MARK: - 3. Components Tab

private struct ComponentsTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedFilter: ClayTone? = .sage

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        VStack(alignment: .leading, spacing: 22) {
            ClaySectionCard("Status Pills (All 5 Semantic States)") {
                FlowLayout(horizontalSpacing: 10, verticalSpacing: 10) {
                    ClayStatusPill("Model Ready", status: .success)
                    ClayStatusPill("Cached Locally", status: .info)
                    ClayStatusPill("Downloading 64%", status: .warning)
                    ClayStatusPill("Sync Failed", status: .error)
                    ClayStatusPill("Idle", status: .idle)
                }
            }

            ClaySectionCard("Filter Chips (with .scrollClipDisabled())") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ClayFilterChip(title: "All", isSelected: selectedFilter == nil, tone: .neutral) {
                            selectedFilter = nil
                        }
                        ForEach(ClayTone.allCases.filter { $0 != .neutral }) { tone in
                            ClayFilterChip(title: tone.rawValue.capitalized, isSelected: selectedFilter == tone, tone: tone) {
                                selectedFilter = selectedFilter == tone ? nil : tone
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
                .scrollClipDisabled()
            }

            ClaySectionCard("Icon Medallions & Orbs") {
                HStack(spacing: 18) {
                    ForEach(ClayTone.allCases) { tone in
                        VStack(spacing: 8) {
                            ClayIconMedallion(tone: tone, systemImage: "sparkles", size: 52, cornerRadius: 18)
                            Text(tone.rawValue.capitalized)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(palette.inkSecondary)
                        }
                    }
                    Spacer()
                    ClayOrb(tone: .peach, systemImage: "mic.fill", size: 74)
                }
            }

            ClaySectionCard("Tag Chips — Raised Clay vs Flat Pastel") {
                VStack(alignment: .leading, spacing: 12) {
                    FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                        ForEach(ClayTone.allCases) { tone in
                            ClayTagChip("raised-\(tone.rawValue)", tone: tone, raised: true)
                        }
                    }
                    FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                        ForEach(ClayTone.allCases) { tone in
                            ClayTagChip("flat-\(tone.rawValue)", tone: tone, raised: false)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 4. Tokens Tab

private struct TokensTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var frauncesSoftness: Double = Double(ClayTokens.Typography.displaySoftness)

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        VStack(alignment: .leading, spacing: 22) {
            ClaySectionCard("Typography · Fraunces (SOFT) + Figtree + JetBrains Mono") {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Warm tactile ceramic clay.")
                        .font(ClayTypography.display(size: 32, weight: 700, softness: CGFloat(frauncesSoftness)))
                        .foregroundStyle(palette.inkPrimary)

                    Text("Figtree keeps everyday notes, labels, and recessed text wells open, friendly, and effortless to read across both oatmeal-cream Day and cocoa-plum Night themes.")
                        .font(ClayTypography.body(size: 15, weight: 400))
                        .foregroundStyle(palette.inkSecondary)

                    HStack(spacing: 14) {
                        Text("Fraunces SOFT")
                            .font(ClayTypography.caption(weight: 700))
                            .foregroundStyle(palette.inkSecondary)
                        Slider(value: $frauncesSoftness, in: 0...100)
                            .tint(palette.accent(for: .peach))
                        Text("\(Int(frauncesSoftness))")
                            .font(ClayTypography.mono(size: 13, weight: 700))
                            .foregroundStyle(palette.accent(for: .peach))
                            .frame(width: 34, alignment: .trailing)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .clayInset(cornerRadius: 16)
                }
            }

            ClaySectionCard("Base Canvas, Surfaces & Ink Hierarchy") {
                HStack(spacing: 14) {
                    swatchTile("canvasTop", color: palette.canvasTop, palette: palette)
                    swatchTile("canvasBottom", color: palette.canvasBottom, palette: palette)
                    swatchTile("surface", color: palette.surface, palette: palette)
                    swatchTile("surfaceInset", color: palette.surfaceInset, palette: palette)
                    swatchTile("inkPrimary", color: palette.inkPrimary, palette: palette)
                    swatchTile("inkSecondary", color: palette.inkSecondary, palette: palette)
                    swatchTile("inkTertiary", color: palette.inkTertiary, palette: palette)
                }
            }

            ClaySectionCard("Semantic Pastel Ramps (Surface / Badge / Accent)") {
                VStack(spacing: 14) {
                    ForEach(ClayTone.allCases) { tone in
                        HStack(spacing: 14) {
                            Text(tone.rawValue.capitalized)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(palette.inkPrimary)
                                .frame(width: 90, alignment: .leading)

                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(palette.material(for: tone).fill)
                                .frame(height: 36)
                                .overlay(Text("Surface").font(.caption2.weight(.bold)).foregroundStyle(palette.inkSecondary))
                                .clayCard(tone: tone, cornerRadius: 12, elevation: .pill)

                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(palette.badgeFill(for: tone))
                                .frame(height: 36)
                                .overlay(Text("Badge").font(.caption2.weight(.bold)).foregroundStyle(palette.accent(for: tone)))

                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(palette.accent(for: tone))
                                .frame(height: 36)
                                .overlay(Text("Accent").font(.caption2.weight(.bold)).foregroundStyle(tone == .neutral ? palette.canvasTop : .white))
                        }
                    }
                }
            }

            ClaySectionCard("Elevation & Motion Tokens") {
                HStack(spacing: 18) {
                    ForEach(ClayElevation.allCases, id: \.self) { tier in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(".\(tier.rawValue)")
                                .font(.system(.headline, design: .rounded, weight: .bold))
                                .foregroundStyle(palette.inkPrimary)
                            Text("Inner light: r\(Int(tier.innerLightRadius)) (\(Int(tier.innerLightOffset.width)), \(Int(tier.innerLightOffset.height)))")
                                .font(.caption2)
                                .foregroundStyle(palette.inkSecondary)
                            Text("Ambient float: r\(Int(tier.ambientRadius)) y\(Int(tier.ambientY))")
                                .font(.caption2)
                                .foregroundStyle(palette.inkSecondary)
                            Text("PBR bevel: \(String(format: "%.2f", tier.pbrBevelDepth))")
                                .font(.caption2)
                                .foregroundStyle(palette.inkSecondary)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .clayCard(tone: .neutral, cornerRadius: 20, elevation: tier)
                    }
                }
            }
        }
    }

    private func swatchTile(_ name: String, color: Color, palette: ClayPalette) -> some View {
        VStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(color)
                .frame(height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(palette.inkTertiary.opacity(0.25), lineWidth: 1)
                )
            Text(name)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(palette.inkSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
    }
}

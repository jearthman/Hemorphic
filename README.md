# Hemorphic

A standalone, multi-platform **Pastel Claymorphism** design system and token library combining:

1. **Canonical W3C DTCG Design Tokens + Style Dictionary v4** (`tokens/` → SwiftUI + CSS + flat JSON)
2. **Blood `0.0.20` 3D PBR & SDF Lighting Pipeline** (`blood/clay3d/` using `pkg/materials`, `pkg/shader`, `pkg/color`, and `pkg/noise`)
3. **Reusable SwiftUI Package** (`Sources/Hemorphic/` — iOS 17+ / macOS 14+, zero `UIKit` dependency, Swift 6 strict concurrency)
4. **Zero-Dependency CSS Tokens, Utility Classes & Interactive WebGL Specimen** (`dist/css/` + `examples/web-specimen/index.html`)

Originally extracted and generalized from the tactile Day/Night pastel Claymorphism aesthetic built for **GutLog**.

---

## Visual Philosophy

- **Warm Oatmeal-Cream Day Palette**: Diagonal `#F5EFE4 → #EDE4D5` canvas, `#FDFAF3` raised clay, `#EEE6D9` recessed wells, and high-contrast `#3B312B` warm cocoa ink.
- **Velvety Cocoa-Plum Night Palette** *(never pure `#000000`)*: `#242028 → #1B181F` canvas, `#322D38` raised velvet plum clay, `#25212A` recessed wells, and `#F6F0E7` luminous cream ink.
- **Automatic Time-of-Day Switching**: `TimeOfDayThemeManager` smoothly transitions between Day (default 6:00 AM–6:59 PM) and Night (7:00 PM–5:59 AM) with configurable schedules and foreground refresh.
- **Six Semantic Pastel Ramps**: `neutral`, `sand`, `peach`, `sage`, `lavender`, and `coral`, plus semantic status dot tones (`success`, `info`, `warning`, `error`, `idle`).
- **Signature Artisanal Typography (SIL OFL Variable Fonts, Bundled)**:
  - **Display & Headings:** **Fraunces** (`SOFT: 55`, `WONK: 0`, optical sizing) — pillowy ceramic serif curves that echo Hemorphic’s matte stoneware aesthetic.
  - **UI & Body:** **Figtree** — warm, open humanist sans-serif for effortless reading in cards, chips, and inset wells.
  - **Metrics & Timers:** **JetBrains Mono** — crisp tabular numerals.
  - Bundled inside the Swift Package (auto-registered via `ClayTypography.registerFonts()`) and available for web via `dist/css/fonts.css`.
- **Two-Tier 3D Fidelity**:
  - **Tier 1 (Classic Clay)**: 5-layer optical `ClayMaterial` (`fill`, `innerLight`, `innerShade`, `ambientShadow`, `contactShadow`) across `.hero`, `.card`, and `.pill` elevations, plus inverted-polarity `.clayInset` wells.
  - **Tier 2 (Blood 3D SDF Clay)**: OpenPBR-calibrated matte clay recipes (`materials.MatSpec`) and a single-source rounded-box SDF WGSL shader (`blood/clay3d/shader.blood`) with analytic dome normals, Oren–Nayar powdery diffuse lighting, warm subsurface rim wrap, ceramic micro-grain, and concave cavity ambient occlusion — compiled by Blood to **MSL 3.x** (`dist/shaders/clay_surface.raw.metal`) and SwiftUI `[[ stitchable ]]` Metal (`Sources/Hemorphic/Generated/ClaySurface3D.metal`), and verified headlessly pixel-by-pixel on CPU via `shader.Shader.render_cpu()`.

---

## Try It Interactively on macOS

Poke around every component, Day/Night/Auto-Time switching, token swatch, and the Blood 3D SDF lighting lab right on your MacBook — no Xcode project setup required:

```sh
# 1. Native macOS SwiftUI Playground (Showcase, 3D Lighting Lab, Components, Tokens)
./scripts/playground.sh

# 2. Browser CSS + WebGL 3D SDF Light-Orbit Specimen
./scripts/playground.sh web

# 3. Open both side-by-side
./scripts/playground.sh all
```

---

## Quick Start

### SwiftUI (Swift Package Manager)

Add `Hemorphic` to your `Package.swift` or Xcode project (iOS 17+ / macOS 14+):

```swift
dependencies: [
    .package(url: "https://github.com/jearthman/Hemorphic.git", from: "1.0.0")
]
```

Use in SwiftUI:

```swift
import SwiftUI
import Hemorphic

@main
struct MyApp: App {
    @State private var themeManager = TimeOfDayThemeManager()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .clayTheme(manager: themeManager, mode: .autoTime)
        }
    }
}

struct HomeView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var rating: Int? = 3

    var body: some View {
        let palette = ClayPalette(scheme: colorScheme)

        ZStack {
            ClayCanvasBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Tier 1 Classic Clay Hero Card
                    HStack(spacing: 16) {
                        ClayIconMedallion(tone: .peach, systemImage: "sun.max.fill")
                        Text("Warm Pastel Clay")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .foregroundStyle(palette.inkPrimary)
                        Spacer()
                    }
                    .padding(18)
                    .clayCard(tone: .peach, cornerRadius: ClayTokens.Radius.hero, elevation: .hero)

                    // Tier 2 Blood-powered 3D SDF Clay Card
                    Text("Physically-lit 3D SDF stoneware surface")
                        .foregroundStyle(palette.inkPrimary)
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .clayCard3D(tone: .sage, elevation: .card)

                    // Recessed Clay Well
                    Text("Recessed inset cavity")
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .clayInset()

                    // Discrete Scale Selector
                    ClayScaleSelector(title: "Intensity", range: 1...5, selection: $rating, tone: .lavender)
                }
                .padding(20)
            }
            .scrollClipDisabled() // Prevents floating clay shadows from clipping on scroll edges
        }
    }
}
```

> **Enabling the compiled Metal `[[ stitchable ]]` shader in Xcode apps:** `ClaySurface3D` automatically detects `default.metallib` in your app bundle (or `shaderBundle`) and gracefully falls back to a dynamic directional optical dome when no `.metallib` is bundled. To activate the full Metal fragment shader in your iOS/macOS app target, include `Sources/Hemorphic/Generated/ClaySurface3D.metal` in your Xcode target’s **Compile Sources** phase (requires Xcode’s Metal Toolchain).

### Web / CSS

Import the committed zero-dependency CSS files (no Node required to consume):

```html
<link rel="stylesheet" href="dist/css/fonts.css" />
<link rel="stylesheet" href="dist/css/tokens.css" />
<link rel="stylesheet" href="dist/css/hemorphic.css" />
```

```html
<body class="clay-canvas" data-theme="light">
  <button class="clay-card clay-hero clay-tone-peach clay-press">
    Soft Pastel Clay
  </button>
  <input class="clay-inset" placeholder="Recessed clay well…" />
</body>
```

Open [`examples/web-specimen/index.html`](./examples/web-specimen/index.html) in any browser to test Day/Night/Auto-Time switching, all six ramps, press physics, and the interactive WebGL 3D SDF clay light-orbit lab.

---

## Repository Layout

```text
Hemorphic/
├── tokens/                             # Canonical W3C DTCG JSON source of truth
│   ├── primitives.colors.json          # Day/Night canvas, surface, ink, 5 pastel ramps & status dots
│   ├── semantic.materials.json         # 5-layer optical ClayMaterial definitions + inset cavity optics
│   ├── elevation.json                  # Hero, card, pill shadow metrics + inset offsets
│   ├── layout.json                     # Continuous radii, spacing, medallion/orb sizes, typography
│   ├── motion.json                     # Squishy press spring physics & time-of-day schedule defaults
│   └── pbr.materials.json              # Shared OpenPBR matte roughness, subsurface, grain & light angles
├── style-dictionary.config.mjs         # Style Dictionary v4 compiler (SwiftUI + CSS + flat JSON)
├── blood/
│   └── clay3d/                         # Blood 0.0.20 PBR material & WGSL -> MSL 3D SDF shader package
│       ├── materials.blood             # OpenPBR `materials.MatSpec` presets + fractal micro-grain
│       ├── shader.blood                # Rounded-box 3D SDF WGSL shader + MSL emitter + CPU renderer
│       ├── main.blood                  # Artifact emitter CLI (`hemorphic_clay.main`)
│       └── clay3d_tests.blood          # Physical invariant, MSL transpile & CPU pixel lighting tests
├── Sources/Hemorphic/
│   ├── Generated/                      # Committed outputs from Style Dictionary v4 & Blood `clay3d`
│   ├── Theme/                          # ClayThemeMode, TimeOfDayThemeManager, ClayMaterial, ClayPalette
│   ├── Surfaces/                       # ClayCanvasBackground, ClayShapeSurface, ClaySurface3D, Modifiers
│   ├── Components/                     # Medallion, Orb, PressStyle, FlowLayout, SectionCard, Chips, ScaleSelector, StatusPill
│   └── Previews/                       # SwiftUI #Preview gallery (Day & Night)
├── Tests/HemorphicTests/               # Swift Testing unit suite
├── dist/
│   ├── css/                            # tokens.css (Style Dictionary) + hemorphic.css (utilities)
│   ├── json/                           # tokens.flat.json
│   └── shaders/                        # clay_surface.wgsl, clay_surface.raw.metal, pbr_materials.json
├── examples/web-specimen/index.html    # Standalone interactive HTML/CSS + WebGL 3D SDF clay specimen
└── scripts/build-all.sh                # Full verification & regeneration script
```

---

## Building & Verifying Locally

```sh
# Install Style Dictionary v4 (dev-only; consumers don't need Node)
npm install

# Run full pipeline: Style Dictionary v4 -> Blood 0.0.20 (check/lint/test/emit) -> SwiftPM test
./scripts/build-all.sh
```

## License

MIT — see [LICENSE](./LICENSE).

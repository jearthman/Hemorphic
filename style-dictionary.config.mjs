import StyleDictionary from 'style-dictionary';
import fs from 'node:fs';
import path from 'node:path';

/**
 * Parse `#RRGGBB` or `rgba(r, g, b, a)` into normalized sRGB RGBA floats `[0..1]`.
 */
function parseColor(raw) {
  const value = String(raw).trim();
  if (value.startsWith('#')) {
    const hex = value.slice(1);
    if (hex.length === 6) {
      const r = parseInt(hex.slice(0, 2), 16) / 255;
      const g = parseInt(hex.slice(2, 4), 16) / 255;
      const b = parseInt(hex.slice(4, 6), 16) / 255;
      return { r, g, b, a: 1 };
    }
    if (hex.length === 8) {
      const r = parseInt(hex.slice(0, 2), 16) / 255;
      const g = parseInt(hex.slice(2, 4), 16) / 255;
      const b = parseInt(hex.slice(4, 6), 16) / 255;
      const a = parseInt(hex.slice(6, 8), 16) / 255;
      return { r, g, b, a };
    }
  }
  const match = value.match(/^rgba?\(\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)(?:\s*,\s*([\d.]+))?\s*\)$/i);
  if (match) {
    return {
      r: parseFloat(match[1]) / 255,
      g: parseFloat(match[2]) / 255,
      b: parseFloat(match[3]) / 255,
      a: match[4] !== undefined ? parseFloat(match[4]) : 1,
    };
  }
  throw new Error(`Unsupported color token value: ${value}`);
}

function fmtFloat(n) {
  const rounded = Number(n.toFixed(4));
  return Number.isInteger(rounded) ? `${rounded}.0` : `${rounded}`;
}

function parseDim(raw) {
  const str = String(raw).trim();
  if (str.endsWith('ms')) return parseFloat(str) / 1000;
  return parseFloat(str.replace(/px$/i, ''));
}

function swiftColorExpr(raw) {
  const { r, g, b, a } = parseColor(raw);
  const base = `Color(red: ${fmtFloat(r)}, green: ${fmtFloat(g)}, blue: ${fmtFloat(b)})`;
  return a < 0.9999 ? `${base}.opacity(${fmtFloat(a)})` : base;
}

function getTokenValue(dictionary, tokenPath) {
  const parts = tokenPath.split('.');
  let node = dictionary.tokens;
  for (const part of parts) {
    if (!node || typeof node !== 'object' || !(part in node)) {
      throw new Error(`Missing token at path: ${tokenPath}`);
    }
    node = node[part];
  }
  return node.$value ?? node.value;
}

function kebab(str) {
  return str.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase();
}

/**
 * Custom Style Dictionary v4 format:
 * Generates `Sources/Hemorphic/Generated/ClayTokens.generated.swift`
 * with strongly typed Day/Night color sets, 5-layer ClayMaterial tokens,
 * elevation geometry, layout, motion, schedule, and PBR lighting constants.
 */
StyleDictionary.registerFormat({
  name: 'hemorphic/swiftui-tokens',
  format: ({ dictionary }) => {
    const val = (p) => getTokenValue(dictionary, p);
    const ramps = ['sand', 'peach', 'sage', 'lavender', 'coral'];
    const materials = ['neutral', 'sand', 'peach', 'sage', 'lavender', 'coral'];
    const statuses = ['success', 'info', 'warning', 'error', 'idle'];

    const emitColorSet = (mode) => {
      const p = `clay.color.${mode}`;
      const rampEntries = ramps
        .map(
          (r) =>
            `            public static let ${r} = RampColors(\n` +
            `                surface: ${swiftColorExpr(val(`${p}.ramp.${r}.surface`))},\n` +
            `                badge: ${swiftColorExpr(val(`${p}.ramp.${r}.badge`))},\n` +
            `                accent: ${swiftColorExpr(val(`${p}.ramp.${r}.accent`))}\n` +
            `            )`
        )
        .join('\n');

      const statusEntries = statuses
        .map((s) => `            public static let ${s}: Color = ${swiftColorExpr(val(`${p}.status.${s}`))}`)
        .join('\n');

      return `        public enum ${mode === 'day' ? 'Day' : 'Night'} {
            public static let canvasTop: Color = ${swiftColorExpr(val(`${p}.canvasTop`))}
            public static let canvasBottom: Color = ${swiftColorExpr(val(`${p}.canvasBottom`))}
            public static let surface: Color = ${swiftColorExpr(val(`${p}.surface`))}
            public static let surfaceInset: Color = ${swiftColorExpr(val(`${p}.surfaceInset`))}
            public static let inkPrimary: Color = ${swiftColorExpr(val(`${p}.inkPrimary`))}
            public static let inkSecondary: Color = ${swiftColorExpr(val(`${p}.inkSecondary`))}
            public static let inkTertiary: Color = ${swiftColorExpr(val(`${p}.inkTertiary`))}

${rampEntries}

            public enum Status {
${statusEntries}
            }
        }`;
    };

    const emitMaterialSet = (mode) => {
      const p = `clay.material.${mode}`;
      const entries = materials
        .map(
          (m) =>
            `            public static let ${m} = ClayMaterial(\n` +
            `                fill: ${swiftColorExpr(val(`${p}.${m}.fill`))},\n` +
            `                innerLight: ${swiftColorExpr(val(`${p}.${m}.innerLight`))},\n` +
            `                innerShade: ${swiftColorExpr(val(`${p}.${m}.innerShade`))},\n` +
            `                ambientShadow: ${swiftColorExpr(val(`${p}.${m}.ambientShadow`))},\n` +
            `                contactShadow: ${swiftColorExpr(val(`${p}.${m}.contactShadow`))}\n` +
            `            )`
        )
        .join('\n');

      return `        public enum ${mode === 'day' ? 'Day' : 'Night'} {
${entries}

            public static let insetTopRimShadow: Color = ${swiftColorExpr(val(`${p}.inset.topRimShadow`))}
            public static let insetBottomCatchLight: Color = ${swiftColorExpr(val(`${p}.inset.bottomCatchLight`))}
        }`;
    };

    const emitElevation = (tier) => {
      const p = `clay.elevation.${tier}`;
      return `        public static let ${tier} = ElevationMetrics(
            innerLightRadius: ${fmtFloat(parseDim(val(`${p}.innerLightRadius`)))},
            innerLightOffset: CGSize(width: ${fmtFloat(parseDim(val(`${p}.innerLightOffsetX`)))}, height: ${fmtFloat(parseDim(val(`${p}.innerLightOffsetY`)))}),
            innerShadeRadius: ${fmtFloat(parseDim(val(`${p}.innerShadeRadius`)))},
            innerShadeOffset: CGSize(width: ${fmtFloat(parseDim(val(`${p}.innerShadeOffsetX`)))}, height: ${fmtFloat(parseDim(val(`${p}.innerShadeOffsetY`)))}),
            ambientRadius: ${fmtFloat(parseDim(val(`${p}.ambientRadius`)))},
            ambientY: ${fmtFloat(parseDim(val(`${p}.ambientOffsetY`)))},
            contactRadius: ${fmtFloat(parseDim(val(`${p}.contactRadius`)))},
            contactY: ${fmtFloat(parseDim(val(`${p}.contactOffsetY`)))}
        )`;
    };

    return `// Auto-generated by Style Dictionary v4 from tokens/*.json — DO NOT EDIT DIRECTLY.
// Run \`npm run build:tokens\` to regenerate.

import SwiftUI

public enum ClayTokens {
    public struct RampColors: Sendable {
        public let surface: Color
        public let badge: Color
        public let accent: Color

        public init(surface: Color, badge: Color, accent: Color) {
            self.surface = surface
            self.badge = badge
            self.accent = accent
        }
    }

    public struct ElevationMetrics: Sendable {
        public let innerLightRadius: CGFloat
        public let innerLightOffset: CGSize
        public let innerShadeRadius: CGFloat
        public let innerShadeOffset: CGSize
        public let ambientRadius: CGFloat
        public let ambientY: CGFloat
        public let contactRadius: CGFloat
        public let contactY: CGFloat
    }

    public enum Colors {
${emitColorSet('day')}

${emitColorSet('night')}
    }

    public enum Materials {
${emitMaterialSet('day')}

${emitMaterialSet('night')}
    }

    public enum Elevation {
${emitElevation('hero')}
${emitElevation('card')}
${emitElevation('pill')}

        public static let insetTopRimRadius: CGFloat = ${fmtFloat(parseDim(val('clay.elevation.inset.topRimRadius')))}
        public static let insetTopRimOffset = CGSize(width: ${fmtFloat(parseDim(val('clay.elevation.inset.topRimOffsetX')))}, height: ${fmtFloat(parseDim(val('clay.elevation.inset.topRimOffsetY')))})
        public static let insetBottomLightRadius: CGFloat = ${fmtFloat(parseDim(val('clay.elevation.inset.bottomLightRadius')))}
        public static let insetBottomLightOffset = CGSize(width: ${fmtFloat(parseDim(val('clay.elevation.inset.bottomLightOffsetX')))}, height: ${fmtFloat(parseDim(val('clay.elevation.inset.bottomLightOffsetY')))})
    }

    public enum Radius {
        public static let tile: CGFloat = ${fmtFloat(parseDim(val('clay.radius.tile')))}
        public static let medallionSm: CGFloat = ${fmtFloat(parseDim(val('clay.radius.medallionSm')))}
        public static let selector: CGFloat = ${fmtFloat(parseDim(val('clay.radius.selector')))}
        public static let medallion: CGFloat = ${fmtFloat(parseDim(val('clay.radius.medallion')))}
        public static let inset: CGFloat = ${fmtFloat(parseDim(val('clay.radius.inset')))}
        public static let cardCompact: CGFloat = ${fmtFloat(parseDim(val('clay.radius.cardCompact')))}
        public static let cta: CGFloat = ${fmtFloat(parseDim(val('clay.radius.cta')))}
        public static let card: CGFloat = ${fmtFloat(parseDim(val('clay.radius.card')))}
        public static let cardLarge: CGFloat = ${fmtFloat(parseDim(val('clay.radius.cardLarge')))}
        public static let hero: CGFloat = ${fmtFloat(parseDim(val('clay.radius.hero')))}
    }

    public enum Spacing {
        public static let xxs: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.xxs')))}
        public static let xs: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.xs')))}
        public static let sm: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.sm')))}
        public static let md: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.md')))}
        public static let lg: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.lg')))}
        public static let xl: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.xl')))}
        public static let xxl: CGFloat = ${fmtFloat(parseDim(val('clay.spacing.xxl')))}
    }

    public enum Size {
        public static let medallionSm: CGFloat = ${fmtFloat(parseDim(val('clay.size.medallionSm')))}
        public static let medallionMd: CGFloat = ${fmtFloat(parseDim(val('clay.size.medallionMd')))}
        public static let medallionLg: CGFloat = ${fmtFloat(parseDim(val('clay.size.medallionLg')))}
        public static let orbMd: CGFloat = ${fmtFloat(parseDim(val('clay.size.orbMd')))}
        public static let orbHero: CGFloat = ${fmtFloat(parseDim(val('clay.size.orbHero')))}
        public static let statusDot: CGFloat = ${fmtFloat(parseDim(val('clay.size.statusDot')))}
    }

    public enum Typography {
        public static let displayFontFamily: String = "Fraunces"
        public static let bodyFontFamily: String = "Figtree"
        public static let monoFontFamily: String = "JetBrains Mono"
        public static let displaySoftness: CGFloat = ${fmtFloat(val('clay.typography.displaySoftness'))}
        public static let displayWonk: CGFloat = ${fmtFloat(val('clay.typography.displayWonk'))}
        public static let displaySize: CGFloat = ${fmtFloat(parseDim(val('clay.typography.displaySize')))}
        public static let pageTitleSize: CGFloat = ${fmtFloat(parseDim(val('clay.typography.pageTitleSize')))}
        public static let eyebrowTracking: CGFloat = ${fmtFloat(parseDim(val('clay.typography.eyebrowTracking')))}
        public static let captionTracking: CGFloat = ${fmtFloat(parseDim(val('clay.typography.captionTracking')))}
    }

    public enum Motion {
        public static let pressScale: CGFloat = ${fmtFloat(val('clay.motion.pressScale'))}
        public static let pressOffsetY: CGFloat = ${fmtFloat(parseDim(val('clay.motion.pressOffsetY')))}
        public static let pressSpringResponse: Double = ${fmtFloat(val('clay.motion.pressSpringResponse'))}
        public static let pressSpringDamping: Double = ${fmtFloat(val('clay.motion.pressSpringDamping'))}
        public static let selectionSpringResponse: Double = ${fmtFloat(val('clay.motion.selectionSpringResponse'))}
        public static let selectionSpringDamping: Double = ${fmtFloat(val('clay.motion.selectionSpringDamping'))}
        public static let themeTransitionDuration: Double = ${fmtFloat(parseDim(val('clay.motion.themeTransitionDuration')))}
    }

    public enum Schedule {
        public static let dayStartHour: Int = ${val('clay.schedule.dayStartHour')}
        public static let nightStartHour: Int = ${val('clay.schedule.nightStartHour')}
        public static let pollIntervalSeconds: Int = ${val('clay.schedule.pollIntervalSeconds')}
    }

    public enum PBR {
        public static let roughness: Float = ${fmtFloat(val('clay.pbr.roughness'))}
        public static let diffuseRoughness: Float = ${fmtFloat(val('clay.pbr.diffuseRoughness'))}
        public static let subsurface: Float = ${fmtFloat(val('clay.pbr.subsurface'))}
        public static let specularWeight: Float = ${fmtFloat(val('clay.pbr.specularWeight'))}
        public static let grainStrength: Float = ${fmtFloat(val('clay.pbr.grainStrength'))}
        public static let bevelDepthHero: Float = ${fmtFloat(val('clay.pbr.bevelDepthHero'))}
        public static let bevelDepthCard: Float = ${fmtFloat(val('clay.pbr.bevelDepthCard'))}
        public static let bevelDepthPill: Float = ${fmtFloat(val('clay.pbr.bevelDepthPill'))}
        public static let dayLightAzimuthDeg: Float = ${fmtFloat(val('clay.pbr.dayLightAzimuthDeg'))}
        public static let dayLightElevationDeg: Float = ${fmtFloat(val('clay.pbr.dayLightElevationDeg'))}
        public static let nightLightAzimuthDeg: Float = ${fmtFloat(val('clay.pbr.nightLightAzimuthDeg'))}
        public static let nightLightElevationDeg: Float = ${fmtFloat(val('clay.pbr.nightLightElevationDeg'))}
    }
}
`;
  },
});

/**
 * Custom Style Dictionary v4 format:
 * Emits Day/Night CSS custom properties plus pre-composed 4-layer CSS `box-shadow`
 * tokens for hero/card/pill clay surfaces and concave inset wells.
 */
StyleDictionary.registerFormat({
  name: 'hemorphic/css-themed',
  format: ({ dictionary }) => {
    const val = (p) => getTokenValue(dictionary, p);
    const ramps = ['sand', 'peach', 'sage', 'lavender', 'coral'];
    const materials = ['neutral', 'sand', 'peach', 'sage', 'lavender', 'coral'];
    const statuses = ['success', 'info', 'warning', 'error', 'idle'];
    const tiers = ['hero', 'card', 'pill'];

    const composeClayShadow = (mode, mat, tier) => {
      const m = `clay.material.${mode}.${mat}`;
      const e = `clay.elevation.${tier}`;
      return [
        `inset ${val(`${e}.innerLightOffsetX`)} ${val(`${e}.innerLightOffsetY`)} ${val(`${e}.innerLightRadius`)} ${val(`${m}.innerLight`)}`,
        `inset ${val(`${e}.innerShadeOffsetX`)} ${val(`${e}.innerShadeOffsetY`)} ${val(`${e}.innerShadeRadius`)} ${val(`${m}.innerShade`)}`,
        `0 ${val(`${e}.ambientOffsetY`)} ${val(`${e}.ambientRadius`)} ${val(`${m}.ambientShadow`)}`,
        `0 ${val(`${e}.contactOffsetY`)} ${val(`${e}.contactRadius`)} ${val(`${m}.contactShadow`)}`,
      ].join(', ');
    };

    const composeInsetShadow = (mode) => {
      const m = `clay.material.${mode}.inset`;
      const e = `clay.elevation.inset`;
      return [
        `inset ${val(`${e}.topRimOffsetX`)} ${val(`${e}.topRimOffsetY`)} ${val(`${e}.topRimRadius`)} ${val(`${m}.topRimShadow`)}`,
        `inset ${val(`${e}.bottomLightOffsetX`)} ${val(`${e}.bottomLightOffsetY`)} ${val(`${e}.bottomLightRadius`)} ${val(`${m}.bottomCatchLight`)}`,
      ].join(', ');
    };

    const emitThemeVars = (mode) => {
      const lines = [];
      const cp = `clay.color.${mode}`;
      for (const key of ['canvasTop', 'canvasBottom', 'surface', 'surfaceInset', 'inkPrimary', 'inkSecondary', 'inkTertiary']) {
        lines.push(`  --clay-${kebab(key)}: ${val(`${cp}.${key}`)};`);
      }
      for (const r of ramps) {
        lines.push(`  --clay-${r}-surface: ${val(`${cp}.ramp.${r}.surface`)};`);
        lines.push(`  --clay-${r}-badge: ${val(`${cp}.ramp.${r}.badge`)};`);
        lines.push(`  --clay-${r}-accent: ${val(`${cp}.ramp.${r}.accent`)};`);
      }
      for (const s of statuses) {
        lines.push(`  --clay-status-${s}: ${val(`${cp}.status.${s}`)};`);
      }
      for (const mat of materials) {
        const mp = `clay.material.${mode}.${mat}`;
        lines.push(`  --clay-mat-${mat}-fill: ${val(`${mp}.fill`)};`);
        lines.push(`  --clay-mat-${mat}-inner-light: ${val(`${mp}.innerLight`)};`);
        lines.push(`  --clay-mat-${mat}-inner-shade: ${val(`${mp}.innerShade`)};`);
        lines.push(`  --clay-mat-${mat}-ambient: ${val(`${mp}.ambientShadow`)};`);
        lines.push(`  --clay-mat-${mat}-contact: ${val(`${mp}.contactShadow`)};`);
        for (const tier of tiers) {
          lines.push(`  --clay-shadow-${mat}-${tier}: ${composeClayShadow(mode, mat, tier)};`);
        }
      }
      lines.push(`  --clay-shadow-inset: ${composeInsetShadow(mode)};`);
      lines.push(`  --clay-light-azimuth: ${val(`clay.pbr.${mode}LightAzimuthDeg`)}deg;`);
      lines.push(`  --clay-light-elevation: ${val(`clay.pbr.${mode}LightElevationDeg`)}deg;`);
      return lines.join('\n');
    };

    const emitStaticVars = () => {
      const lines = [];
      for (const [group, prefix] of [
        ['clay.radius', 'radius'],
        ['clay.spacing', 'space'],
        ['clay.size', 'size'],
      ]) {
        const obj = dictionary.tokens.clay[group.split('.')[1]];
        for (const [k, token] of Object.entries(obj)) {
          lines.push(`  --clay-${prefix}-${kebab(k)}: ${token.$value ?? token.value};`);
        }
      }
      lines.push(`  --clay-font-display: ${val('clay.typography.fontFamilyDisplay')};`);
      lines.push(`  --clay-font-body: ${val('clay.typography.fontFamilyBody')};`);
      lines.push(`  --clay-font-mono: ${val('clay.typography.fontFamilyMono')};`);
      lines.push(`  --clay-display-softness: ${val('clay.typography.displaySoftness')};`);
      lines.push(`  --clay-display-wonk: ${val('clay.typography.displayWonk')};`);
      lines.push(`  --clay-display-size: ${val('clay.typography.displaySize')};`);
      lines.push(`  --clay-page-title-size: ${val('clay.typography.pageTitleSize')};`);
      lines.push(`  --clay-eyebrow-tracking: ${val('clay.typography.eyebrowTracking')};`);
      lines.push(`  --clay-caption-tracking: ${val('clay.typography.captionTracking')};`);
      lines.push(`  --clay-press-scale: ${val('clay.motion.pressScale')};`);
      lines.push(`  --clay-press-offset-y: ${val('clay.motion.pressOffsetY')};`);
      lines.push(`  --clay-theme-transition: ${val('clay.motion.themeTransitionDuration')};`);
      lines.push(`  --clay-pbr-roughness: ${val('clay.pbr.roughness')};`);
      lines.push(`  --clay-pbr-diffuse-roughness: ${val('clay.pbr.diffuseRoughness')};`);
      lines.push(`  --clay-pbr-subsurface: ${val('clay.pbr.subsurface')};`);
      lines.push(`  --clay-pbr-grain: ${val('clay.pbr.grainStrength')};`);
      return lines.join('\n');
    };

    return `/* Auto-generated by Style Dictionary v4 from tokens/*.json — DO NOT EDIT DIRECTLY. */
/* Run \`npm run build:tokens\` to regenerate. */

:root,
[data-theme="light"] {
  color-scheme: light;
${emitStaticVars()}
${emitThemeVars('day')}
}

[data-theme="dark"] {
  color-scheme: dark;
${emitThemeVars('night')}
}

@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
    color-scheme: dark;
${emitThemeVars('night')}
  }
}
`;
  },
});

const sd = new StyleDictionary({
  source: ['tokens/**/*.json'],
  platforms: {
    swiftui: {
      transforms: ['name/camel'],
      buildPath: 'Sources/Hemorphic/Generated/',
      files: [
        {
          destination: 'ClayTokens.generated.swift',
          format: 'hemorphic/swiftui-tokens',
        },
      ],
    },
    css: {
      transforms: ['name/kebab'],
      buildPath: 'dist/css/',
      files: [
        {
          destination: 'tokens.css',
          format: 'hemorphic/css-themed',
        },
      ],
    },
    json: {
      transforms: ['name/kebab'],
      buildPath: 'dist/json/',
      files: [
        {
          destination: 'tokens.flat.json',
          format: 'json/flat',
        },
      ],
    },
  },
});

const checkOnly = process.argv.includes('--check');

if (checkOnly) {
  const outputs = [
    'Sources/Hemorphic/Generated/ClayTokens.generated.swift',
    'dist/css/tokens.css',
    'dist/json/tokens.flat.json',
  ];
  const before = new Map(
    outputs.map((p) => [p, fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : null])
  );
  await sd.buildAllPlatforms();
  let drifted = false;
  for (const p of outputs) {
    const after = fs.readFileSync(p, 'utf8');
    if (before.get(p) !== after) {
      console.error(`Token output drift detected: ${p}`);
      drifted = true;
    }
  }
  if (drifted) {
    process.exit(1);
  }
  console.log('All Style Dictionary v4 token outputs are up to date.');
} else {
  await sd.buildAllPlatforms();
  console.log('Built Hemorphic tokens via Style Dictionary v4.');
}

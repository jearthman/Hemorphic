import CoreText
import Foundation
import SwiftUI
import Testing
@testable import Hemorphic

@Suite("Hemorphic Design System")
struct HemorphicTests {
    private func dateAt(hour: Int) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 6
        components.day = 15
        components.hour = hour
        components.minute = 30
        return Calendar(identifier: .gregorian).date(from: components)!
    }

    @Test("TimeOfDayThemeManager defaults to Day (6 AM – 6:59 PM) and Night (7 PM – 5:59 AM)")
    @MainActor
    func timeOfDayScheduleDefaults() {
        let cal = Calendar(identifier: .gregorian)
        let morning = TimeOfDayThemeManager(date: dateAt(hour: 6), calendar: cal)
        let evening = TimeOfDayThemeManager(date: dateAt(hour: 19), calendar: cal)
        let lateNight = TimeOfDayThemeManager(date: dateAt(hour: 2), calendar: cal)

        #expect(morning.isDaytime == true)
        #expect(morning.automaticColorScheme == .light)
        #expect(morning.effectiveColorScheme(for: .autoTime) == .light)
        #expect(morning.effectiveColorScheme(for: .dark) == .dark)

        #expect(evening.isDaytime == false)
        #expect(evening.automaticColorScheme == .dark)
        #expect(evening.effectiveColorScheme(for: .autoTime) == .dark)
        #expect(evening.effectiveColorScheme(for: .light) == .light)

        #expect(lateNight.isDaytime == false)
        #expect(lateNight.scheduleSummary.contains("6:00 AM"))
        #expect(morning.scheduleSummary.contains("7:00 PM"))
    }

    @Test("Custom ClayDaylightSchedule thresholds work cleanly")
    @MainActor
    func customSchedule() {
        let cal = Calendar(identifier: .gregorian)
        let custom = ClayDaylightSchedule(dayStartHour: 8, nightStartHour: 21, pollIntervalSeconds: 30)
        let early = TimeOfDayThemeManager(date: dateAt(hour: 7), calendar: cal, schedule: custom)
        let dusk = TimeOfDayThemeManager(date: dateAt(hour: 20), calendar: cal, schedule: custom)

        #expect(early.isDaytime == false)
        #expect(dusk.isDaytime == true)
        #expect(early.scheduleSummary.contains("8:00 AM"))
        #expect(dusk.scheduleSummary.contains("9:00 PM"))
    }

    @Test("ClayElevation metrics scale monotonically from pill -> card -> hero")
    func elevationHierarchy() {
        let pill = ClayElevation.pill
        let card = ClayElevation.card
        let hero = ClayElevation.hero

        #expect(pill.innerLightRadius < card.innerLightRadius)
        #expect(card.innerLightRadius < hero.innerLightRadius)
        #expect(pill.ambientRadius < card.ambientRadius)
        #expect(card.ambientRadius < hero.ambientRadius)
        #expect(pill.ambientY < card.ambientY)
        #expect(card.ambientY < hero.ambientY)
        #expect(pill.contactY < card.contactY)
        #expect(card.contactY < hero.contactY)
    }

    @Test("ClayPalette resolves distinct Day and Night materials for every ClayTone")
    func paletteTonesAndSchemes() {
        let day = ClayPalette(scheme: .light)
        let night = ClayPalette(scheme: .dark)

        #expect(day.isDark == false)
        #expect(night.isDark == true)

        for tone in ClayTone.allCases {
            let dayMat = day.material(for: tone)
            let nightMat = night.material(for: tone)
            #expect(dayMat != nightMat)
        }

        // Accent and badge material builders return valid materials
        let accent = day.accent(for: .peach)
        let badge = day.badgeFill(for: .peach)
        #expect(day.accentMaterial(color: accent).fill == accent)
        #expect(day.badgeMaterial(fill: badge, accent: accent).fill == badge)
        #expect(day.medallionMaterial(fill: badge).fill == badge)
    }

    @Test("Blood-generated ClaySurface3D.metal resource is bundled in Hemorphic")
    func bundledMetalShaderExists() {
        let metalURL = Bundle.module.url(forResource: "ClaySurface3D", withExtension: "metal")
            ?? Bundle.module.url(forResource: "default", withExtension: "metallib")
        #expect(metalURL != nil)
    }

    @Test("Clay3DLighting standard presets match PBR tokens")
    func lightingPresets() {
        let dayLight = Clay3DLighting.standard(for: .light)
        let nightLight = Clay3DLighting.standard(for: .dark)

        #expect(dayLight.roughness == ClayTokens.PBR.roughness)
        #expect(dayLight.subsurface == ClayTokens.PBR.subsurface)
        #expect(dayLight.grainStrength == ClayTokens.PBR.grainStrength)
        #expect(dayLight.elevationRadians > nightLight.elevationRadians)
    }

    @Test("Bundled SIL OFL Fraunces, Figtree, and JetBrains Mono fonts register and resolve")
    func bundledTypographyResolves() {
        #expect(ClayTypography.bundledFontURL(named: "Fraunces-Variable") != nil)
        #expect(ClayTypography.bundledFontURL(named: "Figtree-Variable") != nil)
        #expect(ClayTypography.bundledFontURL(named: "JetBrainsMono-Variable") != nil)

        ClayTypography.registerFonts()

        let fraunces = ClayTypography.frauncesCTFont(size: 36, weight: 700, softness: 55)
        let figtree = ClayTypography.variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: 16, weight: 500)
        let jbMono = ClayTypography.variableCTFont(family: ClayTokens.Typography.monoFontFamily, size: 14, weight: 600)

        #expect(CTFontCopyFamilyName(fraunces) as String == "Fraunces")
        #expect(CTFontCopyFamilyName(figtree) as String == "Figtree")
        #expect(CTFontCopyFamilyName(jbMono) as String == "JetBrains Mono")
    }
}

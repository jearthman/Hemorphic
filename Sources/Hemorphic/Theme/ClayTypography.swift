import CoreText
import Foundation
import SwiftUI

/// Hemorphic's signature open-source (SIL OFL) variable typography pairing:
/// - **Display & Headings:** Fraunces (variable `SOFT`, `WONK`, `opsz`, `wght`) — pillowy ceramic warmth
/// - **UI & Body:** Figtree (variable `wght`) — open, friendly humanist legibility
/// - **Tabular / Timers / Code:** JetBrains Mono (variable `wght`) — crisp monospaced precision
///
/// Bundled `.ttf` files are registered automatically on first access or via `ClayTypography.registerFonts()`.
public enum ClayTypography {
    private final class RegistrationGuard: @unchecked Sendable {
        private let lock = NSLock()
        private var registered = false

        func runOnce(_ block: () -> Void) {
            lock.lock()
            defer { lock.unlock() }
            guard !registered else { return }
            block()
            registered = true
        }
    }

    private static let guardOnce = RegistrationGuard()

    private static let bundledFontFiles = [
        "Fraunces-Variable",
        "Figtree-Variable",
        "JetBrainsMono-Variable",
    ]

    /// Registers Hemorphic's bundled SIL OFL variable fonts for the current process.
    /// Safe to call multiple times from any thread.
    public static func registerFonts() {
        guardOnce.runOnce {
            for name in bundledFontFiles {
                guard let url = bundledFontURL(named: name) else { continue }
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    /// Locates a bundled `.ttf` font inside `Bundle.module`.
    public static func bundledFontURL(named name: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: "ttf", subdirectory: "Fonts")
            ?? Bundle.module.url(forResource: name, withExtension: "ttf")
    }

    // MARK: - Display & Headings (Fraunces Variable)

    /// Hero display title in Fraunces Variable with Hemorphic's default `SOFT = 55` ceramic curve.
    public static func display(
        size: CGFloat = ClayTokens.Typography.displaySize,
        weight: CGFloat = 700,
        softness: CGFloat = ClayTokens.Typography.displaySoftness,
        wonk: CGFloat = ClayTokens.Typography.displayWonk
    ) -> Font {
        Font(frauncesCTFont(size: size, weight: weight, softness: softness, wonk: wonk))
    }

    /// Page title in Fraunces Variable (`32pt`, `SOFT = 50`).
    public static func pageTitle(
        size: CGFloat = ClayTokens.Typography.pageTitleSize,
        weight: CGFloat = 700,
        softness: CGFloat = 50
    ) -> Font {
        Font(frauncesCTFont(size: size, weight: weight, softness: softness, wonk: ClayTokens.Typography.displayWonk))
    }

    /// Card hero title in Fraunces Variable (`20pt`, `SOFT = 50`).
    public static func title3(
        size: CGFloat = 20,
        weight: CGFloat = 700,
        softness: CGFloat = 50
    ) -> Font {
        Font(frauncesCTFont(size: size, weight: weight, softness: softness, wonk: ClayTokens.Typography.displayWonk))
    }

    /// Section / CTA headline in Fraunces Variable (`17pt`, `SOFT = 45`).
    public static func headline(
        size: CGFloat = 17,
        weight: CGFloat = 700,
        softness: CGFloat = 45
    ) -> Font {
        Font(frauncesCTFont(size: size, weight: weight, softness: softness, wonk: ClayTokens.Typography.displayWonk))
    }

    // MARK: - UI & Body (Figtree Variable)

    public static func body(size: CGFloat = 16, weight: CGFloat = 400) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: weight))
    }

    public static func subheadline(size: CGFloat = 14, weight: CGFloat = 500) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: weight))
    }

    public static func footnote(size: CGFloat = 13, weight: CGFloat = 500) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: weight))
    }

    public static func caption(size: CGFloat = 12, weight: CGFloat = 600) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: weight))
    }

    public static func caption2(size: CGFloat = 11, weight: CGFloat = 600) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: weight))
    }

    public static func eyebrow(size: CGFloat = 11) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.bodyFontFamily, size: size, weight: 700))
    }

    // MARK: - Monospace / Timers / Metrics (JetBrains Mono Variable)

    public static func mono(size: CGFloat = 14, weight: CGFloat = 600) -> Font {
        Font(variableCTFont(family: ClayTokens.Typography.monoFontFamily, size: size, weight: weight)).monospacedDigit()
    }

    // MARK: - CoreText Variable Font Resolution

    public static func frauncesCTFont(
        size: CGFloat,
        weight: CGFloat = 700,
        softness: CGFloat = ClayTokens.Typography.displaySoftness,
        wonk: CGFloat = ClayTokens.Typography.displayWonk
    ) -> CTFont {
        registerFonts()
        let clampedOpsz = max(9.0, min(144.0, size))
        let variations: [NSNumber: NSNumber] = [
            NSNumber(value: fourCC("wght")): NSNumber(value: Double(max(100, min(900, weight)))),
            NSNumber(value: fourCC("SOFT")): NSNumber(value: Double(max(0, min(100, softness)))),
            NSNumber(value: fourCC("WONK")): NSNumber(value: Double(max(0, min(1, wonk)))),
            NSNumber(value: fourCC("opsz")): NSNumber(value: Double(clampedOpsz)),
        ]
        let attributes: [CFString: Any] = [
            kCTFontFamilyNameAttribute: ClayTokens.Typography.displayFontFamily,
            kCTFontVariationAttribute: variations,
        ]
        let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

    public static func variableCTFont(
        family: String,
        size: CGFloat,
        weight: CGFloat = 400
    ) -> CTFont {
        registerFonts()
        let variations: [NSNumber: NSNumber] = [
            NSNumber(value: fourCC("wght")): NSNumber(value: Double(max(100, min(900, weight)))),
        ]
        let attributes: [CFString: Any] = [
            kCTFontFamilyNameAttribute: family,
            kCTFontVariationAttribute: variations,
        ]
        let descriptor = CTFontDescriptorCreateWithAttributes(attributes as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

    private static func fourCC(_ tag: String) -> UInt32 {
        var result: UInt32 = 0
        for scalar in tag.unicodeScalars.prefix(4) {
            result = (result << 8) | (scalar.value & 0xFF)
        }
        return result
    }
}

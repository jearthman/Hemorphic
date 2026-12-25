import Foundation
import SwiftUI

/// Appearance mode controlling whether Hemorphic follows the automatic Day/Night
/// time-of-day schedule or stays pinned to Day (Cream Light) or Night (Cocoa Dark).
public enum ClayThemeMode: String, CaseIterable, Codable, Identifiable, Sendable {
    case autoTime
    case light
    case dark

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .autoTime: "Automatic (Time of Day)"
        case .light: "Day (Cream Light)"
        case .dark: "Night (Cocoa Dark)"
        }
    }
}

/// Configurable local-hour thresholds for automatic Day/Night switching.
public struct ClayDaylightSchedule: Equatable, Codable, Sendable {
    public var dayStartHour: Int
    public var nightStartHour: Int
    public var pollIntervalSeconds: Int

    public static let `default` = ClayDaylightSchedule(
        dayStartHour: ClayTokens.Schedule.dayStartHour,
        nightStartHour: ClayTokens.Schedule.nightStartHour,
        pollIntervalSeconds: ClayTokens.Schedule.pollIntervalSeconds
    )

    public init(
        dayStartHour: Int = ClayTokens.Schedule.dayStartHour,
        nightStartHour: Int = ClayTokens.Schedule.nightStartHour,
        pollIntervalSeconds: Int = ClayTokens.Schedule.pollIntervalSeconds
    ) {
        self.dayStartHour = max(0, min(23, dayStartHour))
        self.nightStartHour = max(0, min(23, nightStartHour))
        self.pollIntervalSeconds = max(1, pollIntervalSeconds)
    }

    public func isDaytime(hour: Int) -> Bool {
        if dayStartHour < nightStartHour {
            return hour >= dayStartHour && hour < nightStartHour
        } else if dayStartHour > nightStartHour {
            return hour >= dayStartHour || hour < nightStartHour
        }
        return true
    }
}

/// Automatically tracks local time of day so apps switch smoothly between
/// warm oatmeal-cream Day mode (default 6:00 AM – 6:59 PM) and velvety cocoa-plum Night mode (7:00 PM – 5:59 AM).
@MainActor
@Observable
public final class TimeOfDayThemeManager {
    public private(set) var currentHour: Int
    public let schedule: ClayDaylightSchedule
    private var refreshTask: Task<Void, Never>?

    public init(
        date: Date = .now,
        calendar: Calendar = .current,
        schedule: ClayDaylightSchedule = .default
    ) {
        self.schedule = schedule
        self.currentHour = calendar.component(.hour, from: date)
    }

    public var isDaytime: Bool {
        schedule.isDaytime(hour: currentHour)
    }

    public var automaticColorScheme: ColorScheme {
        isDaytime ? .light : .dark
    }

    public var scheduleSummary: String {
        if isDaytime {
            return "Daytime (Light) · Switches to Dark at \(Self.formatHour(schedule.nightStartHour))"
        } else {
            return "Nighttime (Dark) · Switches to Light at \(Self.formatHour(schedule.dayStartHour))"
        }
    }

    public func effectiveColorScheme(for mode: ClayThemeMode) -> ColorScheme {
        switch mode {
        case .autoTime: automaticColorScheme
        case .light: .light
        case .dark: .dark
        }
    }

    public func refreshNow(date: Date = .now, calendar: Calendar = .current) {
        let hour = calendar.component(.hour, from: date)
        if hour != currentHour {
            currentHour = hour
        }
    }

    public func startMonitoring() {
        guard refreshTask == nil else { return }
        let interval = schedule.pollIntervalSeconds
        refreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(interval))
                self?.refreshNow()
            }
        }
    }

    public func stopMonitoring() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    private static func formatHour(_ hour: Int) -> String {
        let normalized = ((hour % 24) + 24) % 24
        if normalized == 0 { return "12:00 AM" }
        if normalized < 12 { return "\(normalized):00 AM" }
        if normalized == 12 { return "12:00 PM" }
        return "\(normalized - 12):00 PM"
    }
}

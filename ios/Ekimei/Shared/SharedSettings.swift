import SwiftUI
import AppIntents
import WidgetKit

// MARK: - Options (shared by the app, the configurable widget and the Left / Right widgets)

enum TravelDirection: String, AppEnum, Codable {
    case forward, reverse
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Direction")
    static let caseDisplayRepresentations: [TravelDirection: DisplayRepresentation] = [
        .forward: "Towards the end of the list",
        .reverse: "Towards the start of the list",
    ]
}

enum RideMode: String, AppEnum, Codable, CaseIterable, Identifiable {
    case off, every5, every15, every30
    var id: String { rawValue }
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Ride mode")
    static let caseDisplayRepresentations: [RideMode: DisplayRepresentation] = [
        .off: "Off",
        .every5: "Next station every 5 minutes",
        .every15: "Next station every 15 minutes",
        .every30: "Next station every 30 minutes",
    ]
    var minutes: Int {
        switch self { case .off: 0; case .every5: 5; case .every15: 15; case .every30: 30 }
    }
    var label: String {
        switch self { case .off: "Off"; case .every5: "Every 5 minutes"; case .every15: "Every 15 minutes"; case .every30: "Every 30 minutes" }
    }
}

enum Appearance: String, AppEnum, Codable, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Appearance")
    static let caseDisplayRepresentations: [Appearance: DisplayRepresentation] = [
        .system: "Match system", .light: "Washi (cream)", .dark: "Night (green)",
    ]
    var label: String {
        switch self { case .system: "Auto"; case .light: "Washi"; case .dark: "Night" }
    }
}

/// What sits behind the sign. "Black" and "None" drop the colour panel and the wave pattern.
enum Backdrop: String, AppEnum, Codable, CaseIterable, Identifiable {
    case panel, black, clear
    var id: String { rawValue }
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Background")
    static let caseDisplayRepresentations: [Backdrop: DisplayRepresentation] = [
        .panel: "Sign colours", .black: "Black", .clear: "None (transparent)",
    ]
    var label: String {
        switch self { case .panel: "Sign colours"; case .black: "Black"; case .clear: "None" }
    }
}

/// What runs along the bottom of the sign.
enum MapStyle: String, Codable, CaseIterable, Identifiable {
    case full, arrow, none
    var id: String { rawValue }
    var label: String {
        switch self { case .full: "Stations"; case .arrow: "Arrow only"; case .none: "Off" }
    }
}

enum ClockFormat: String, Codable, CaseIterable, Identifiable {
    case auto, h12, h24
    var id: String { rawValue }
    var label: String { switch self { case .auto: "Match phone"; case .h12: "12-hour"; case .h24: "24-hour" } }
}

enum DateFormatStyle: String, Codable, CaseIterable, Identifiable {
    case full, short, weekday
    var id: String { rawValue }
    var label: String { switch self { case .full: "Full"; case .short: "Short"; case .weekday: "With weekday" } }
}

/// Colour of the vertical rule, "次は" and the small labels.
enum AccentStyle: String, Codable, CaseIterable, Identifiable {
    case sign, line
    var id: String { rawValue }
    var label: String { switch self { case .sign: "Sign green"; case .line: "Line colour" } }
}

/// Which parts of the sign are shown.

struct SignOptions: Equatable {
    var showDate = true
    var showNext = true
    var map: MapStyle = .full
    var showSeal = true
    var showLineMark = true
    var showKana = true
    var showRomaji = true
    var showNeighbours = true
    var bigClock = false
    var clock: ClockFormat = .auto
    var dateFormat: DateFormatStyle = .full
    var accent: AccentStyle = .sign
}

// MARK: - Settings stored in the App Group

/// What the app saves and the Left / Right widgets read. Change `groupID` to your own App Group
/// (and the matching entry in project.yml) before building.
struct SignSettings: Codable, Equatable {
    var lineID = "yamanote"
    var index = 19
    var reversed = false
    var appearance: Appearance = .system
    var backdrop: Backdrop = .panel
    var ride: RideMode = .off
    /// Width of the gap between the Left and Right widgets, in sign units (6 is about right on iPhone).
    var seam: Double = 6
    /// What to show (optional so settings saved by older versions still load).
    var showDate: Bool? = true
    var showNext: Bool? = true
    var map: MapStyle? = .full
    var showSeal: Bool? = true
    var showLineMark: Bool? = true
    var showKana: Bool? = true
    var showRomaji: Bool? = true
    var showNeighbours: Bool? = true
    var bigClock: Bool? = false
    var clock: ClockFormat? = .auto
    var dateFormat: DateFormatStyle? = .full
    var accent: AccentStyle? = .sign
    var options: SignOptions { SignOptions(showDate: showDate ?? true, showNext: showNext ?? true, map: map ?? .full,
                                    showSeal: showSeal ?? true, showLineMark: showLineMark ?? true,
                                    showKana: showKana ?? true, showRomaji: showRomaji ?? true,
                                    showNeighbours: showNeighbours ?? true, bigClock: bigClock ?? false,
                                    clock: clock ?? .auto, dateFormat: dateFormat ?? .full, accent: accent ?? .sign) }

    static let groupID = "group.com.bshayler.ekimei"
    private static let key = "signSettings"
    private static var defaults: UserDefaults { UserDefaults(suiteName: groupID) ?? .standard }

    static func load() -> SignSettings {
        if let data = defaults.data(forKey: key), let s = try? JSONDecoder().decode(SignSettings.self, from: data) { return s }
        var s = SignSettings()
        s.index = Line.find(s.lineID)?.start ?? 0
        return s
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) { Self.defaults.set(data, forKey: Self.key) }
        WidgetCenter.shared.reloadAllTimelines()
    }

    var line: Line { Line.find(lineID) ?? Line.all[0] }
    var safeIndex: Int { min(max(index, 0), line.stations.count - 1) }
    var dir: Int { (line.loop ? -1 : 1) * (reversed ? -1 : 1) }
}

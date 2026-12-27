import SwiftUI
import WidgetKit

@main
struct EkimeiWidgetBundle: WidgetBundle {
    var body: some Widget {
        EkimeiLeftWidget()
        EkimeiRightWidget()
        EkimeiWidget()
    }
}

// MARK: - Timeline

struct SignEntry: TimelineEntry {
    let date: Date
    let line: Line
    let index: Int
    let dir: Int            // +1 or -1: which way "next" lies in the station list
    let appearance: Appearance
    let backdrop: Backdrop
    var seam: CGFloat = 6
    var opts = SignOptions()
}

enum SignTimeline {
    static var fallbackLine: Line { Line.find("yamanote") ?? Line.all[0] }

    static func placeholder() -> SignEntry {
        let l = fallbackLine
        return SignEntry(date: .now, line: l, index: l.start, dir: -1, appearance: .system, backdrop: .panel)
    }

    /// One entry, or in ride mode the next 12 hours of stations. Entries are free; only reloads count against the budget.
    static func make(line: Line, index: Int, dir: Int, ride: RideMode,
                     appearance: Appearance, backdrop: Backdrop, seam: CGFloat = 6, opts: SignOptions = SignOptions()) -> Timeline<SignEntry> {
        // A widget view is drawn once per entry, so the clock only changes if there is an entry for every minute.
        let minutes = ride.minutes
        let start = Date(timeIntervalSinceReferenceDate: (Date().timeIntervalSinceReferenceDate / 60).rounded(.down) * 60)
        let entries = (0..<180).map { m -> SignEntry in
            let steps = minutes > 0 ? m / minutes : 0
            let pos = line.advance(from: index, dir: dir, steps: steps)
            return SignEntry(date: start.addingTimeInterval(Double(m * 60)),
                             line: line, index: pos.index, dir: pos.dir, appearance: appearance, backdrop: backdrop, seam: seam, opts: opts)
        }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

// MARK: Configurable widget provider

struct Provider: AppIntentTimelineProvider {
    /// Resolves the configured line and station, or Shibuya when nothing has been picked yet.
    private func base(_ cfg: StationSignIntent) -> (line: Line, index: Int, dir: Int) {
        var line = SignTimeline.fallbackLine
        if let id = cfg.line?.id, let l = Line.find(id) { line = l }
        var index = line.start
        if let id = cfg.station?.id {
            let parts = id.split(separator: ":")
            if parts.count == 2, parts[0] == Substring(line.id), let i = Int(parts[1]),
               line.stations.indices.contains(i) { index = i }
        }
        let natural = line.loop ? -1 : 1
        return (line, index, cfg.direction == .forward ? natural : -natural)
    }

    func placeholder(in context: Context) -> SignEntry { SignTimeline.placeholder() }

    func snapshot(for cfg: StationSignIntent, in context: Context) async -> SignEntry {
        let b = base(cfg)
        return SignEntry(date: .now, line: b.line, index: b.index, dir: b.dir, appearance: cfg.appearance, backdrop: cfg.backdrop)
    }

    func timeline(for cfg: StationSignIntent, in context: Context) async -> Timeline<SignEntry> {
        let b = base(cfg)
        return SignTimeline.make(line: b.line, index: b.index, dir: b.dir, ride: cfg.ride,
                                 appearance: cfg.appearance, backdrop: cfg.backdrop)
    }
}

// MARK: Left / Right provider (reads the settings saved by the app)

struct SharedProvider: TimelineProvider {
    private func entry() -> SignEntry {
        let s = SignSettings.load()
        return SignEntry(date: .now, line: s.line, index: s.safeIndex, dir: s.dir, appearance: s.appearance, backdrop: s.backdrop, seam: CGFloat(s.seam), opts: s.options)
    }

    func placeholder(in context: Context) -> SignEntry { SignTimeline.placeholder() }
    func getSnapshot(in context: Context, completion: @escaping (SignEntry) -> Void) { completion(entry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SignEntry>) -> Void) {
        let s = SignSettings.load()
        completion(SignTimeline.make(line: s.line, index: s.safeIndex, dir: s.dir, ride: s.ride,
                                     appearance: s.appearance, backdrop: s.backdrop, seam: CGFloat(s.seam), opts: s.options))
    }
}

// MARK: - View

struct EkimeiEntryView: View {
    let entry: SignEntry
    var part: SignPart = .full

    @Environment(\.colorScheme) private var scheme
    @Environment(\.showsWidgetContainerBackground) private var showsBackground

    private var theme: SignTheme {
        // StandBy removes the container background and shows widgets on black.
        SignTheme.resolve(appearance: entry.appearance, backdrop: entry.backdrop,
                          scheme: scheme, forceDark: !showsBackground)
    }

    private var fill: Color {
        switch entry.backdrop {
        case .panel: return theme.paper
        case .black: return .black
        case .clear: return .clear
        }
    }

    var body: some View {
        SignView(line: entry.line, index: entry.index, dir: entry.dir, theme: theme,
                 backdrop: entry.backdrop, part: part, seam: entry.seam, opts: entry.opts, now: entry.date)
            .containerBackground(for: .widget) { fill }
    }
}

// MARK: - Widgets

struct EkimeiWidget: Widget {
    let kind = "EkimeiWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: StationSignIntent.self, provider: Provider()) { entry in
            EkimeiEntryView(entry: entry)
        }
        .configurationDisplayName("Station Sign")
        .description("A Japanese station name sign with a live clock.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct EkimeiLeftWidget: Widget {
    let kind = "EkimeiLeftWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SharedProvider()) { entry in
            EkimeiEntryView(entry: entry, part: .left)
        }
        .configurationDisplayName("Sign – Left")
        .description("The station name. Pair with Sign – Right in StandBy. Set it up in the Ekimei app.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

struct EkimeiRightWidget: Widget {
    let kind = "EkimeiRightWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SharedProvider()) { entry in
            EkimeiEntryView(entry: entry, part: .right)
        }
        .configurationDisplayName("Sign – Right")
        .description("The clock and line map. Pair with Sign – Left in StandBy. Set it up in the Ekimei app.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}

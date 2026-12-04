import AppIntents
import WidgetKit

// MARK: - Line entity

struct LineEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Line")
    static let defaultQuery = LineQuery()

    let id: String
    let title: String
    let company: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)", subtitle: "\(company)")
    }

    init?(id: String) {
        guard let line = Line.find(id) else { return nil }
        self.id = id; title = line.name; company = line.company
    }

    static var everyLine: [LineEntity] { Line.all.compactMap { LineEntity(id: $0.id) } }
}

struct LineQuery: EntityStringQuery {
    func entities(for identifiers: [String]) async throws -> [LineEntity] {
        identifiers.compactMap { LineEntity(id: $0) }
    }

    func entities(matching string: String) async throws -> [LineEntity] {
        let q = string.lowercased()
        return LineEntity.everyLine.filter { $0.title.lowercased().contains(q) || $0.company.lowercased().contains(q) }
    }

    func suggestedEntities() async throws -> [LineEntity] { LineEntity.everyLine }

    func defaultResult() async -> LineEntity? { LineEntity(id: "yamanote") }
}

// MARK: - Station entity

/// A station on one particular line. Interchange stations appear once per line.
/// The id is "<line id>:<index>", e.g. "yamanote:19".
struct StationEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Station")
    static let defaultQuery = StationQuery()

    let id: String
    let title: String
    let lineName: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)", subtitle: "\(lineName)")
    }

    init?(id: String) {
        let parts = id.split(separator: ":")
        guard parts.count == 2, let i = Int(parts[1]),
              let line = Line.find(String(parts[0])), line.stations.indices.contains(i) else { return nil }
        let s = line.stations[i]
        self.id = id
        self.title = "\(line.pre)\(s.number)  \(s.kanji)  \(s.romaji)"
        self.lineName = line.name
    }

    static func stations(of line: Line) -> [StationEntity] {
        line.stations.indices.compactMap { StationEntity(id: "\(line.id):\($0)") }
    }
}

/// Lists only the stations of the line chosen in the same widget configuration, so the picker stays short.
struct StationQuery: EntityStringQuery {
    @IntentParameterDependency<StationSignIntent>(\.$line)
    var intent

    private var selectedLine: Line {
        if let id = intent?.line?.id, let line = Line.find(id) { return line }
        return Line.find("yamanote") ?? Line.all[0]
    }

    func entities(for identifiers: [String]) async throws -> [StationEntity] {
        identifiers.compactMap { StationEntity(id: $0) }
    }

    func entities(matching string: String) async throws -> [StationEntity] {
        let q = string.lowercased()
        return StationEntity.stations(of: selectedLine).filter { $0.title.lowercased().contains(q) }
    }

    func suggestedEntities() async throws -> [StationEntity] { StationEntity.stations(of: selectedLine) }

    func defaultResult() async -> StationEntity? {
        let line = selectedLine
        return StationEntity(id: "\(line.id):\(line.start)")
    }
}

// MARK: - Options

enum TravelDirection: String, AppEnum {
    case forward, reverse
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Direction")
    static let caseDisplayRepresentations: [TravelDirection: DisplayRepresentation] = [
        .forward: "Towards the end of the list",
        .reverse: "Towards the start of the list",
    ]
}

enum RideMode: String, AppEnum {
    case off, every5, every15, every30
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
}

enum Appearance: String, AppEnum {
    case system, light, dark
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Appearance")
    static let caseDisplayRepresentations: [Appearance: DisplayRepresentation] = [
        .system: "Match system", .light: "White sign", .dark: "Black sign",
    ]
}

// MARK: - Widget configuration

struct StationSignIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Station sign"
    static let description = IntentDescription("Show a JR-style station sign.")

    @Parameter(title: "Line")
    var line: LineEntity?

    @Parameter(title: "Station")
    var station: StationEntity?

    @Parameter(title: "Direction", default: .forward)
    var direction: TravelDirection

    @Parameter(title: "Ride mode", default: .off)
    var ride: RideMode

    @Parameter(title: "Appearance", default: .system)
    var appearance: Appearance
}

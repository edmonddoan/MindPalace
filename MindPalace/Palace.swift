import Foundation

struct Stop: Codable, Identifiable, Equatable {
    var id = UUID()
    var place: String { didSet { if oldValue != place { picture = nil } } }
    var fact: String { didSet { if oldValue != fact { picture = nil } } }
    var scene: String {
        didSet { if oldValue != scene { picture = nil } }
    }
    var picture: Data?
}

struct Palace: Codable, Identifiable {
    var id = UUID()
    var name: String
    var stops: [Stop]
    var score: Int?

    static let example = Palace(name: "The first three planets", stops: [
        Stop(place: "Front door", fact: "Mercury", scene: "A silver thermometer bursts and liquid mercury rolls under the door."),
        Stop(place: "Hall mirror", fact: "Venus", scene: "A Venus flytrap snaps at your reflection."),
        Stop(place: "Kitchen sink", fact: "Earth", scene: "A spinning globe fills the sink and the oceans spill onto your feet.")
    ])
}

extension String {
    var clean: String { trimmingCharacters(in: .whitespacesAndNewlines) }
    var lines: [String] { split(whereSeparator: \.isNewline).map { String($0).clean }.filter { !$0.isEmpty } }
}

enum Archive {
    static let file = URL.applicationSupportDirectory.appending(path: "Palaces.json")
    static func load(from url: URL = file) throws -> [Palace] {
        let data: Data
        if FileManager.default.fileExists(atPath: url.path) {
            data = try Data(contentsOf: url)
        } else if let legacy = UserDefaults.standard.data(forKey: "palaces-v1"), !legacy.isEmpty {
            data = legacy
        } else { return [.example] }
        return try JSONDecoder().decode([Palace].self, from: data)
    }

    static func write(_ items: [Palace], to url: URL = file) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(items).write(to: url, options: .atomic)
    }
}

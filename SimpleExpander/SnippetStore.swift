import Foundation
import Combine

struct Snippet: Identifiable, Codable, Equatable {
    var id = UUID()
    var trigger: String      // e.g. "addr"
    var expansion: String    // e.g. "123 Main St, Springfield"
}

final class SnippetStore: ObservableObject {
    @Published var snippets: [Snippet] = [] {
        didSet { save() }
    }

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory,
                                           in: .userDomainMask)[0]
            .appendingPathComponent("SimpleExpander", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("snippets.json")
    }()

    init() {
        load()
        if snippets.isEmpty {
            snippets = [
                Snippet(trigger: "addr", expansion: "123 Main Street, Springfield, IL"),
                Snippet(trigger: "sig",  expansion: "Best regards,\nYour Name"),
                Snippet(trigger: "date", expansion: "{{date}}")  // {{date}} expands live
            ]
        }
    }

    /// Returns the expansion for a given trigger, or nil if none matches.
    func expansion(for trigger: String) -> String? {
        guard let raw = snippets.first(where: { $0.trigger == trigger })?.expansion else {
            return nil
        }
        return raw.replacingOccurrences(of: "{{date}}", with: Self.today())
    }

    private static func today() -> String {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f.string(from: Date())
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([Snippet].self, from: data)
        else { return }
        snippets = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(snippets) else { return }
        try? data.write(to: fileURL)
    }
}

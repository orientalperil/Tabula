import SwiftUI

struct SnippetListView: View {
    @EnvironmentObject var store: SnippetStore
    @State private var selection: Snippet.ID?

    var body: some View {
        NavigationSplitView {
            List(selection: $selection) {
                ForEach($store.snippets) { $snippet in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(snippet.trigger)
                            .font(.system(.body, design: .monospaced))
                            .fontWeight(.medium)
                        Text(snippet.expansion.replacingOccurrences(of: "\n", with: " "))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .tag(snippet.id)
                }
                .onDelete { store.snippets.remove(atOffsets: $0) }
            }
            .navigationSplitViewColumnWidth(min: 190, ideal: 210)
            .toolbar {
                Button {
                    let new = Snippet(trigger: "new", expansion: "Replacement text")
                    store.snippets.append(new)
                    selection = new.id
                } label: { Image(systemName: "plus") }
            }
        } detail: {
            if let id = selection,
               let idx = store.snippets.firstIndex(where: { $0.id == id }) {
                SnippetEditor(snippet: $store.snippets[idx])
            } else {
                Text("Select a snippet, or press + to add one.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct SnippetEditor: View {
    @Binding var snippet: Snippet

    var body: some View {
        Form {
            Section("Trigger") {
                TextField("e.g. addr", text: $snippet.trigger)
                    .font(.system(.body, design: .monospaced))
            }
            Section("Expands to") {
                TextEditor(text: $snippet.expansion)
                    .font(.body)
                    .frame(minHeight: 160)
            }
            Text("Type the trigger in any app, then press Tab to expand it. Use {{date}} inside the expansion to insert today's date.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

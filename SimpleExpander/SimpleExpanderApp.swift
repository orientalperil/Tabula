import SwiftUI

@main
struct SimpleExpanderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // A normal WindowGroup gives us a real app window and a Dock icon.
        // The snippet editor lives here; the expansion engine runs in the
        // background, started by the AppDelegate.
        WindowGroup("SimpleExpander") {
            SnippetListView()
                .environmentObject(appDelegate.store)
                .frame(minWidth: 560, minHeight: 440)
        }
        .windowResizability(.contentMinSize)
    }
}

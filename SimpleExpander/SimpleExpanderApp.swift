import SwiftUI

@main
struct SimpleExpanderApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // A normal WindowGroup gives us a real app window and a Dock icon.
        // The snippet editor lives here; the expansion engine runs in the
        // background, started by the AppDelegate.
        WindowGroup("SimpleExpander") {
            VStack(spacing: 0) {
                PermissionsView(permissions: appDelegate.permissions)
                SnippetListView()
            }
            .environmentObject(appDelegate.store)
            .frame(minWidth: 560, minHeight: 540)
        }
        .windowResizability(.contentMinSize)
    }
}

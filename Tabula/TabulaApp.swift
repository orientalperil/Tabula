import SwiftUI

@main
struct TabulaApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // A normal WindowGroup gives us a real app window and a Dock icon.
        // The snippet editor lives here; the expansion engine runs in the
        // background, started by the AppDelegate.
        WindowGroup("Tabula") {
            VStack(spacing: 0) {
                PermissionsView(permissions: appDelegate.permissions)
                SnippetListView()
            }
            .environmentObject(appDelegate.store)
            .frame(minWidth: 560, idealWidth: 640, maxWidth: 900,
                   minHeight: 540, idealHeight: 560, maxHeight: 760)
        }
        .windowResizability(.contentSize)
        .commands {
            // There's only ever one editor window, so drop the
            // File > New Window item (and its ⌘N shortcut) that
            // WindowGroup adds by default
            CommandGroup(replacing: .newItem) { }
        }
    }
}

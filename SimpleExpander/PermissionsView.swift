import SwiftUI

/// Banner shown above the snippet list describing exactly which permissions are
/// missing, with buttons that jump straight to the right System Settings pane.
struct PermissionsView: View {
    @ObservedObject var permissions: PermissionsMonitor

    private var allGood: Bool { permissions.tapRunning }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: allGood ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundStyle(allGood ? .green : .orange)
                Text(allGood ? "Expansion is active" : "Expansion is not running")
                    .fontWeight(.semibold)
            }

            PermissionRow(
                title: "Accessibility",
                detail: "Required. Lets SimpleExpander watch for your trigger and swallow the Tab key.",
                granted: permissions.accessibility,
                openSettings: permissions.openAccessibilitySettings
            )

            if !allGood {
                Text("After switching a toggle on, macOS may require you to quit and reopen SimpleExpander for it to take effect.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(allGood ? Color.green.opacity(0.08) : Color.orange.opacity(0.10))
        .overlay(Divider(), alignment: .bottom)
    }
}

private struct PermissionRow: View {
    let title: String
    let detail: String
    let granted: Bool
    let openSettings: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(granted ? .green : .red)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).fontWeight(.medium)
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if !granted {
                Button("Open Settings…", action: openSettings)
                    .controlSize(.small)
            }
        }
    }
}

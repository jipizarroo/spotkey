import SwiftUI

@main
struct SpotKeyApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        MenuBarExtra("SpotKey", systemImage: model.status.icon) {
            Text(model.status.label)

            switch model.status {
            case .needsAccessibility:
                Button("Open Accessibility Settings…") { model.openPrivacySettings("Privacy_Accessibility") }
            case .needsAutomation:
                Button("Open Automation Settings…") { model.openPrivacySettings("Privacy_Automation") }
            default:
                EmptyView()
            }

            Divider()
            Toggle("Control Spotify", isOn: $model.isEnabled)
            Toggle("Open at Login", isOn: $model.opensAtLogin)
            Divider()
            Button("Quit SpotKey") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}

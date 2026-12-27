import SwiftUI
import AppKit

@main struct MyApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    private let host = Host.shared

    var body: some Scene {
        WindowGroup {
            ShellView(host: host)
                .frame(minWidth: 800, minHeight: 600)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                Button("Restart") { host.restart() }.keyboardShortcut("r", modifiers: [.command, .shift])
                Button("Reset API Key...") { host.resetKey() }
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        Host.shared.confirmDiscard("Quit") ? .terminateNow : .terminateCancel
    }
}

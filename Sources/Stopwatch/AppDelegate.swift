import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var controller: StatusItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        controller = StatusItemController()
    }

    /// Opening Stopwatch.app again (for example from Finder) asks the running
    /// app to reopen; answer that by spawning another Stopwatch Instance.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        InstanceLauncher.launchNewInstance()
        return false
    }
}
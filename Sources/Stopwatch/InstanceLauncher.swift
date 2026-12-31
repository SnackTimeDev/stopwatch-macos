import AppKit

enum InstanceLauncher {
    static func launchNewInstance() {
        if Bundle.main.bundleURL.pathExtension == "app" {
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.createsNewApplicationInstance = true
            NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { _, error in
                if let error {
                    fputs("Failed to launch a new Stopwatch Instance: \(error)\n", stderr)
                }
            }
        } else if let executableURL = Bundle.main.executableURL {
            // Allows `swift run` from an unbundled build too.
            let process = Process()
            process.executableURL = executableURL
            do {
                try process.run()
            } catch {
                fputs("Failed to launch a new Stopwatch Instance: \(error)\n", stderr)
            }
        }
    }
}
import Foundation

public enum ElapsedTimeFormatter {
    /// Formats whole seconds as fixed-width HH:MM:SS; hours grow past 99.
    public static func string(from seconds: TimeInterval) -> String {
        let safeSeconds = seconds.isFinite ? max(0, seconds) : 0
        let total = Int(floor(safeSeconds))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let secs = total % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
}
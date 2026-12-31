import Foundation
import Darwin

/// Monotonic clock that keeps advancing while the Mac is asleep.
public enum ContinuousUptimeClock {
    private static let timebase: (numer: UInt32, denom: UInt32) = {
        var info = mach_timebase_info_data_t()
        mach_timebase_info(&info)
        return (info.numer, info.denom)
    }()

    public static func now() -> TimeInterval {
        let ticks = mach_continuous_time()
        let nanoseconds = Double(ticks) * Double(timebase.numer) / Double(timebase.denom)
        return nanoseconds / 1_000_000_000
    }
}
import Foundation

public enum RunState: Equatable, Sendable {
    case stopped
    case running
    case paused
}

/// The timing state of one Stopwatch Instance.
public final class StopwatchEngine {
    private let now: () -> TimeInterval
    private var accumulated: TimeInterval = 0
    private var runStartedAt: TimeInterval?
    public private(set) var state: RunState = .stopped

    public init(now: @escaping () -> TimeInterval = ContinuousUptimeClock.now) {
        self.now = now
    }

    public var elapsed: TimeInterval {
        guard state == .running, let runStartedAt else {
            return accumulated
        }
        return accumulated + max(0, now() - runStartedAt)
    }

    public var isRunning: Bool {
        state == .running
    }

    /// Stopped starts; Running pauses; Paused resumes.
    public func toggle() {
        switch state {
        case .stopped, .paused:
            runStartedAt = now()
            state = .running
        case .running:
            if let runStartedAt {
                accumulated += max(0, now() - runStartedAt)
            }
            runStartedAt = nil
            state = .paused
        }
    }

    /// Stops the stopwatch and zeroes Elapsed Time.
    public func reset() {
        accumulated = 0
        runStartedAt = nil
        state = .stopped
    }
}
import Foundation
import Testing
@testable import StopwatchCore

private final class FakeClock {
    var now: TimeInterval

    init(_ start: TimeInterval = 1_000) {
        now = start
    }

    func advance(_ interval: TimeInterval) {
        now += interval
    }
}

@Suite("StopwatchEngine")
struct StopwatchEngineTests {
    @Test func freshEngineIsStoppedAtZero() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        #expect(engine.state == .stopped)
        #expect(engine.elapsed == 0)
        #expect(engine.isRunning == false)
        #expect(ElapsedTimeFormatter.string(from: engine.elapsed) == "00:00:00")
    }

    @Test func firstToggleStartsFromZeroAndElapsedAdvances() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        #expect(engine.state == .running)
        #expect(engine.isRunning)

        clock.advance(65)
        #expect(abs(engine.elapsed - 65) < 0.000_001)
    }

    @Test func pauseFreezesElapsedAndAdvancingClockDoesNotChangeIt() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(10)
        engine.toggle()

        #expect(engine.state == .paused)
        #expect(engine.isRunning == false)
        #expect(abs(engine.elapsed - 10) < 0.000_001)

        clock.advance(30)
        #expect(abs(engine.elapsed - 10) < 0.000_001)
    }

    @Test func resumeContinuesFromFrozenElapsed() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(10)
        engine.toggle() // pause at 10
        clock.advance(30) // paused time does not count
        engine.toggle() // resume
        clock.advance(5)

        #expect(engine.state == .running)
        #expect(abs(engine.elapsed - 15) < 0.000_001)
    }

    @Test func resetFromRunningStopsAndZeroes() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(12)
        engine.reset()

        #expect(engine.state == .stopped)
        #expect(engine.elapsed == 0)

        clock.advance(10)
        #expect(engine.elapsed == 0)
    }

    @Test func resetFromPausedStopsAndZeroes() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(12)
        engine.toggle()
        engine.reset()

        #expect(engine.state == .stopped)
        #expect(engine.elapsed == 0)
    }

    @Test func resetWhileStoppedAtZeroIsHarmlessAndStaysStopped() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.reset()

        #expect(engine.state == .stopped)
        #expect(engine.elapsed == 0)
    }

    @Test func toggleAfterResetStartsANewRun() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(12)
        engine.reset()
        clock.advance(50)
        engine.toggle()
        clock.advance(3)

        #expect(engine.state == .running)
        #expect(abs(engine.elapsed - 3) < 0.000_001)
    }

    @Test func elapsedIncludesTimeBeforeSleepLikeGap() {
        let clock = FakeClock()
        let engine = StopwatchEngine(now: { clock.now })

        engine.toggle()
        clock.advance(8 * 3600 + 17) // large jump, as if the Mac slept

        #expect(abs(engine.elapsed - Double(8 * 3600 + 17)) < 0.000_001)
    }
}

@Suite("ElapsedTimeFormatter")
struct ElapsedTimeFormatterTests {
    @Test func formatsWholeSeconds() {
        #expect(ElapsedTimeFormatter.string(from: 0) == "00:00:00")
        #expect(ElapsedTimeFormatter.string(from: 1) == "00:00:01")
        #expect(ElapsedTimeFormatter.string(from: 59) == "00:00:59")
        #expect(ElapsedTimeFormatter.string(from: 60) == "00:01:00")
        #expect(ElapsedTimeFormatter.string(from: 3599) == "00:59:59")
        #expect(ElapsedTimeFormatter.string(from: 3600) == "01:00:00")
        #expect(ElapsedTimeFormatter.string(from: 86_399) == "23:59:59")
    }

    @Test func floorsFractionalSeconds() {
        #expect(ElapsedTimeFormatter.string(from: 0.999) == "00:00:00")
        #expect(ElapsedTimeFormatter.string(from: 1.999) == "00:00:01")
        #expect(ElapsedTimeFormatter.string(from: 61.9) == "00:01:01")
    }

    @Test func hoursContinuePastNinetyNine() {
        #expect(ElapsedTimeFormatter.string(from: 100 * 3600) == "100:00:00")
    }

    @Test func clampsInvalidNegativeAndNonFiniteValues() {
        #expect(ElapsedTimeFormatter.string(from: -5) == "00:00:00")
        #expect(ElapsedTimeFormatter.string(from: .nan) == "00:00:00")
        #expect(ElapsedTimeFormatter.string(from: .infinity) == "00:00:00")
    }
}
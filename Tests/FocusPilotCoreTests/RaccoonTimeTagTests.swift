import Foundation
import Testing
@testable import FocusPilotCore

@Suite("Raccoon time tag")
struct RaccoonTimeTagTests {
    private let start = wednesdayMorningInBogota

    private func session(_ phase: SessionPhase, minutes: Double = 25) -> FocusSession {
        FocusSession(id: UUID(), taskID: 1, action: "Explain baseline results", mode: .normal,
                     startedAt: start, plannedEnd: start.addingTimeInterval(minutes * 60), phase: phase)
    }

    private func timer(minutes: Double = 20, endedAt: Date? = nil) -> QuickTimer {
        QuickTimer(id: 1, label: nil, startedAt: start, plannedEnd: start.addingTimeInterval(minutes * 60), endedAt: endedAt)
    }

    private func at(_ seconds: TimeInterval) -> Date { start.addingTimeInterval(seconds) }

    @Test func aRunningSessionShowsWholeMinutesLeftRoundedUp() {
        #expect(RaccoonTimeTag.text(session: session(.running), quickTimer: nil, at: at(52)) == "25 min")
        #expect(RaccoonTimeTag.text(session: session(.running), quickTimer: nil, at: at(24 * 60 + 30)) == "1 min")
    }

    @Test func aPausedSessionSaysSo() {
        let paused = session(.paused(since: at(7 * 60)))
        #expect(RaccoonTimeTag.text(session: paused, quickTimer: nil, at: at(30 * 60)) == "Paused · 18 min")
    }

    @Test func aBreakShowsTheBreakTimeLeft() {
        let onBreak = session(.onBreak(until: at(10 * 60), movesEnd: true))
        #expect(RaccoonTimeTag.text(session: onBreak, quickTimer: nil, at: at(6 * 60)) == "Break · 4 min")
    }

    @Test func aQuickTimerShowsItsMinutesLeft() {
        #expect(RaccoonTimeTag.text(session: nil, quickTimer: timer(), at: at(5 * 60 + 10)) == "15 min")
    }

    @Test func aQuickTimerPastItsEndSaysTimesUp() {
        #expect(RaccoonTimeTag.text(session: nil, quickTimer: timer(), at: at(21 * 60)) == "Time’s up")
    }

    // Owner request, 2026-12-03, reversing the first choice of the session's time.
    @Test func theQuickTimerWinsOverASession() {
        #expect(RaccoonTimeTag.text(session: session(.running), quickTimer: timer(), at: at(60)) == "19 min")
        #expect(RaccoonTimeTag.text(session: session(.running), quickTimer: timer(endedAt: at(30)), at: at(60)) == "24 min")
    }

    @Test func nothingRunningShowsNoTag() {
        let ended = session(.ended(at: at(60), reason: .completed))
        #expect(RaccoonTimeTag.text(session: nil, quickTimer: nil, at: at(60)) == nil)
        #expect(RaccoonTimeTag.text(session: ended, quickTimer: timer(endedAt: at(60)), at: at(120)) == nil)
    }

    // The raccoon stays on screen during a quick timer too (owner request, 2026-12-03).
    @Test func aRunningQuickTimerKeepsTheRaccoonWorking() {
        #expect(RaccoonActivity(quickTimer: timer()) == .working)
        #expect(RaccoonActivity(quickTimer: timer(endedAt: at(60))) == nil)
        #expect(RaccoonActivity(quickTimer: nil) == nil)
    }
}

extension RaccoonTimeTagTests {
    @Test func timePastTheEndReadsZero() {
        #expect(RaccoonTimeTag.text(session: session(.running), quickTimer: nil, at: at(26 * 60)) == "0 min")
        let onBreak = session(.onBreak(until: at(10 * 60)))
        #expect(RaccoonTimeTag.text(session: onBreak, quickTimer: nil, at: at(11 * 60)) == "Break · 0 min")
    }

    @Test func aQuickTimerAtItsEndSaysTimesUp() {
        #expect(RaccoonTimeTag.text(session: nil, quickTimer: timer(), at: at(20 * 60)) == "Time’s up")
    }

    @Test func anEndedSessionLeavesTheQuickTimersTime() {
        let ended = session(.ended(at: at(60), reason: .completed))
        #expect(RaccoonTimeTag.text(session: ended, quickTimer: timer(), at: at(10 * 60)) == "10 min")
    }

    @Test func aQuickTimerShowsTheWorkingRaccoonWithItsNote() {
        let presence = RaccoonPresence.resolve(mode: .staysOnScreen, activity: RaccoonActivity(quickTimer: timer()),
                                               isWindowOpen: false, peek: nil, note: "1 result to review")
        #expect(presence?.poseID == RaccoonPresence.workingPose)
        #expect(presence?.note == "1 result to review")
    }
}

import Foundation

/// The small tag under the floating raccoon, so the time left shows without
/// pointing at it (owner request, 2026-12-03): a running quick timer's whole
/// minutes left, rounded up, else the focus session's; the quick timer wins
/// when both run (owner request, same day). It changes once a minute;
/// pointing at the raccoon still shows the exact times.
public enum RaccoonTimeTag {
    public static func text(session: FocusSession?, quickTimer: QuickTimer?, at now: Date) -> String? {
        if let quickTimer, quickTimer.isRunning {
            let left = quickTimer.remaining(at: now)
            return left > 0 ? minutes(left) : "Time’s up"
        }
        if let session {
            switch session.phase {
            case .running: return minutes(session.remaining(at: now))
            case .paused: return "Paused · " + minutes(session.remaining(at: now))
            case .onBreak(let until, _): return "Break · " + minutes(until.timeIntervalSince(now))
            case .ended: return nil
            }
        }
        return nil
    }

    private static func minutes(_ seconds: TimeInterval) -> String {
        "\(Int((max(0, seconds) / 60).rounded(.up))) min"
    }
}

extension RaccoonActivity {
    /// Working while a quick timer runs, so the raccoon and its time tag
    /// show then too (owner request, 2026-12-03); nil otherwise.
    public init?(quickTimer: QuickTimer?) {
        guard quickTimer?.isRunning == true else { return nil }
        self = .working
    }
}

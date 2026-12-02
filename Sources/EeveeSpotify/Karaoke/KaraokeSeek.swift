import EeveeSpotifyC
import Foundation

enum KaraokeSeek {
    private static let playerLock = NSLock()
    private static weak var storedPlayer: AnyObject?
    private static weak var livePlayer: AnyObject?
    static func captureLivePlayer(_ value: AnyObject) {
        playerLock.lock(); livePlayer = value; playerLock.unlock()
    }
    static var player: AnyObject? {
        get { playerLock.lock(); defer { playerLock.unlock() }; return livePlayer ?? storedPlayer }
        set { playerLock.lock(); storedPlayer = newValue; playerLock.unlock() }
    }

    static func observe(_ state: AnyObject) {
        guard let facts = ShrubPlaybackFacts(state) else { return }
        KaraokePlaybackTracker.shared.processStateChange(state: facts as NSDictionary)
        if #available(iOS 26.0, *), let track = facts["uri"] as? String {
            let paused = (facts["paused"] as? NSNumber)?.boolValue
            DispatchQueue.main.async {
                guard EvolvedInterfaceAvailability.usesNativeTabletInterface else { return }
                TabletGlassPlaybackUpdates.receive(track: track, paused: paused)
            }
        }
    }

    static func refresh() -> KaraokePlaybackSnapshot {
        if let player, let facts = ShrubReadLivePlayback(player) {
            KaraokePlaybackTracker.shared.processStateChange(state: facts as NSDictionary)
        }
        return KaraokePlaybackTracker.shared.snapshot()
    }

    static func setPaused(_ paused: Bool) -> Bool {
        guard Thread.isMainThread, let player else { return false }
        return ShrubSetPlaybackPaused(player, paused)
    }

    static func seek(milliseconds: Int, trackID: String? = nil) -> Bool {
        guard Thread.isMainThread, milliseconds >= 0 else { return false }
        if let trackID, let playing = KaraokePlaybackTracker.shared.playerReportedTrackId(), playing != trackID { return false }
        let seconds = Double(milliseconds) / 1000
        if let player, ShrubSeekPlaybackSeconds(player, seconds) { KaraokePlaybackTracker.shared.didSeek(milliseconds: milliseconds); return true }
        if let player = statefulPlayer, ShrubSeekPlaybackSeconds(player, seconds) { KaraokePlaybackTracker.shared.didSeek(milliseconds: milliseconds); return true }
        return false
    }
}

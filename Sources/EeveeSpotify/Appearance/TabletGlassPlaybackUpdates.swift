import Foundation

@MainActor
enum TabletGlassPlaybackUpdates {
    private static var lastTrack: String?
    private static var lastPaused: Bool?
    private static var revision = 0

    static func receive(track: String, paused: Bool?) {
        guard track != lastTrack || paused != lastPaused else { return }
        lastTrack = track
        lastPaused = paused
        revision &+= 1
        let update = revision
        NativeTabletGlass.refreshAfterPlaybackChange()
        // The cold mini-player can attach after track metadata and artwork arrive.
        for delay in [0.08, 0.3, 0.8, 1.6] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                guard revision == update else { return }
                NativeTabletGlass.refreshAfterPlaybackChange()
            }
        }
    }
}

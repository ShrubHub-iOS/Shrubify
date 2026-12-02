import Foundation

enum LaunchRecoveryPolicy {
    static let pendingKey = "ShrubifyLaunchProbePending"
    static let manualKey = "ShrubifyStabilityMode"
    private static let legacyRecoveryKey = "ShrubifyRecoveredIncompleteLaunch"
    private static let migrationKey = "ShrubifyLaunchProbeV2"
    private static let interruptionsKey = "ShrubifyStartupInterruptions"

    static func begin(in defaults: UserDefaults) -> Bool {
        if !defaults.bool(forKey: migrationKey) {
            if defaults.bool(forKey: legacyRecoveryKey) { defaults.removeObject(forKey: manualKey) }
            defaults.removeObject(forKey: legacyRecoveryKey)
            defaults.removeObject(forKey: pendingKey)
            defaults.set(true, forKey: migrationKey)
        }
        let interruptions = defaults.bool(forKey: pendingKey)
            ? min(2, defaults.integer(forKey: interruptionsKey) + 1) : 0
        defaults.set(interruptions, forKey: interruptionsKey)
        defaults.set(true, forKey: pendingKey)
        _ = defaults.synchronize()
        return interruptions >= 2 && !defaults.bool(forKey: manualKey)
    }

    static func complete(in defaults: UserDefaults) {
        guard defaults.bool(forKey: pendingKey) else { return }
        defaults.set(false, forKey: pendingKey)
        defaults.removeObject(forKey: interruptionsKey)
        _ = defaults.synchronize()
    }
}

import Foundation

enum LaunchRecoveryPolicy {
    static let manualKey = "ShrubifyStabilityMode"

    static func migrate(in defaults: UserDefaults) {
        if defaults.bool(forKey: "ShrubifyRecoveredIncompleteLaunch"),
           !defaults.bool(forKey: "ShrubifyLaunchProbeV2") {
            defaults.removeObject(forKey: manualKey)
        }
        for key in ["ShrubifyRecoveredIncompleteLaunch", "ShrubifyLaunchProbePending",
                    "ShrubifyStartupInterruptions", "ShrubifyLaunchProbeV2"] where defaults.object(forKey: key) != nil {
            defaults.removeObject(forKey: key)
        }
    }
}

import Foundation

enum LaunchRecovery {
    static var stabilityMode: Bool {
        UserDefaults.standard.bool(forKey: LaunchRecoveryPolicy.manualKey)
    }

    static func begin() {
        LaunchRecoveryPolicy.migrate(in: .standard)
    }
}

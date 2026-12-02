import Foundation
import UIKit

enum LaunchRecovery {
    private(set) static var isRecovering = false
    private static var lifecycleObservers: [NSObjectProtocol] = []

    static var stabilityMode: Bool {
        isRecovering || UserDefaults.standard.bool(forKey: LaunchRecoveryPolicy.manualKey)
    }

    static func begin() {
        let defaults = UserDefaults.standard
        isRecovering = LaunchRecoveryPolicy.begin(in: defaults)
        if isRecovering {
            eeveeBreadcrumb("Recovery: two startups did not reach the foreground")
        }
        let notifications = [
            UIApplication.didBecomeActiveNotification,
            UIApplication.willResignActiveNotification,
            UIApplication.didEnterBackgroundNotification,
            UIApplication.willTerminateNotification
        ]
        for name in notifications {
            lifecycleObservers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                LaunchRecoveryPolicy.complete(in: defaults)
            })
        }
        DispatchQueue.main.async {
            if UIApplication.shared.applicationState == .active {
                LaunchRecoveryPolicy.complete(in: defaults)
            }
        }
    }
}

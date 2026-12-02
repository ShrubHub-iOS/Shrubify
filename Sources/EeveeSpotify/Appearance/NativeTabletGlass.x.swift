import UIKit
import Orion
import ObjectiveC.runtime

struct NativeTabletTabGlassGroup: HookGroup {}
struct NativeTabletMiniGlassGroup: HookGroup {}
struct NativeTabletNavigationGroup: HookGroup {}
struct NativeTabletCompactTabGroup: HookGroup {}
struct NativeTabletMiniControllerGroup: HookGroup {}
struct NativeTabletMiniContainerGroup: HookGroup {}
struct NativeTabletMiniStackGroup: HookGroup {}
struct NativeTabletRegularTabGroup: HookGroup {}
struct NativeTabletSystemTabContainerGroup: HookGroup {}
struct NativeTabletCompactPlayerGroup: HookGroup {}
struct NativeTabletPlayerContentGroup: HookGroup {}

@MainActor
private enum TabletGlassLayoutQueue {
    private static let queued = NSHashTable<UIView>.weakObjects()

    static func schedule(_ view: UIView, apply: @escaping @MainActor (UIView) -> Void) {
        guard !queued.contains(view) else { return }
        queued.add(view)
        DispatchQueue.main.async { [weak view] in
            guard let view else { return }
            queued.remove(view)
            apply(view)
        }
    }
}

// Intentionally limited to the two bar hosts. Never hook a cell, image or
// button base class: scrolling Home must not run any Shrubify glass layout.
class NativeTabletTabGlassHook: ClassHook<UIView> {
    typealias Group = NativeTabletTabGlassGroup
    static let targetName = "NavigationUI_TabBarImpl.TabBarView"
    func layoutSubviews() {
        orig.layoutSubviews()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view) { NativeTabletGlass.layout(.tabs, in: $0) } }
    }
    func didMoveToWindow() {
        orig.didMoveToWindow()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view) { NativeTabletGlass.layout(.tabs, in: $0) } }
    }
}

class NativeTabletCompactTabHook: ClassHook<UIView> {
    typealias Group = NativeTabletCompactTabGroup
    static let targetName = "_TtC23NavigationUI_TabBarImpl17TabBarCompactView"

    func layoutSubviews() {
        orig.layoutSubviews()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view, apply: NativeTabletGlass.layoutCompactTabs) }
    }
}

class NativeTabletRegularTabHook: ClassHook<UIView> {
    typealias Group = NativeTabletRegularTabGroup
    static let targetName = "_TtC23NavigationUI_TabBarImpl17TabBarRegularView"

    func layoutSubviews() {
        orig.layoutSubviews()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view, apply: NativeTabletGlass.layoutCompactTabs) }
    }
}

class NativeTabletMiniGlassHook: ClassHook<UIView> {
    typealias Group = NativeTabletMiniGlassGroup
    static let targetName = "_TtC22NowPlaying_BarPageImplP33_CCC0D2EEA6D4725EECD8965E8C38C86D20TouchPassthroughView"
    func layoutSubviews() {
        orig.layoutSubviews()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view, apply: NativeTabletGlass.layoutMiniWrapper) }
    }
    func didMoveToWindow() {
        orig.didMoveToWindow()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view, apply: NativeTabletGlass.layoutMiniWrapper) }
    }
}

class NativeTabletNavigationHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletNavigationGroup
    static let targetName = "_TtC23NavigationUI_TabBarImpl19TabBarContainerImpl"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            guard let root = controller.viewIfLoaded else { return }
            TabletGlassLayoutQueue.schedule(root, apply: NativeTabletGlass.layoutNavigation)
        }
    }
}

class NativeTabletSystemTabContainerHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletSystemTabContainerGroup
    static let targetName = "_TtC23NavigationUI_TabBarImpl21NativeTabBarContainer"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            guard let root = controller.viewIfLoaded else { return }
            TabletGlassLayoutQueue.schedule(root, apply: NativeTabletGlass.layoutNavigation)
        }
    }
}

class NativeTabletMiniControllerHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletMiniControllerGroup
    static let targetName = "_TtC18NowPlaying_BarImpl27NowPlayingBarViewController"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            if let view = controller.viewIfLoaded {
                TabletGlassLayoutQueue.schedule(view) { NativeTabletGlass.layoutMiniControllerView($0) }
            }
        }
    }
}

class NativeTabletMiniContainerHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletMiniContainerGroup
    static let targetName = "_TtC18NowPlaying_BarImpl36NowPlayingBarContainerViewController"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            if let view = controller.viewIfLoaded {
                TabletGlassLayoutQueue.schedule(view) { NativeTabletGlass.layoutMiniControllerView($0, isContentController: false) }
            }
        }
    }
}

class NativeTabletCompactPlayerHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletCompactPlayerGroup
    static let targetName = "_TtC22NowPlaying_BarPageImpl31CompactNowPlayingViewController"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            guard let view = controller.viewIfLoaded else { return }
            NativeTabletGlass.layoutMiniControllerView(view, isContentController: false)
        }
    }
}

class NativeTabletPlayerContentHook: ClassHook<UIViewController> {
    typealias Group = NativeTabletPlayerContentGroup
    static let targetName = "_TtC18NowPlaying_BarImpl35ContentViewControllerImplementation"

    func viewDidLayoutSubviews() {
        orig.viewDidLayoutSubviews()
        let controller = target
        onMainThreadSync {
            guard let view = controller.viewIfLoaded else { return }
            NativeTabletGlass.layoutMiniControllerView(view)
        }
    }
}

class NativeTabletMiniStackHook: ClassHook<UIView> {
    typealias Group = NativeTabletMiniStackGroup
    static let targetName = "_TtC18NowPlaying_BarImpl21NowPlayingBarTopStack"

    func layoutSubviews() {
        orig.layoutSubviews()
        let view = target
        onMainThreadSync { TabletGlassLayoutQueue.schedule(view, apply: NativeTabletGlass.layoutMiniStack) }
    }
}

func activateNativeTabletGlass() {
    guard #available(iOS 26.0, *), EvolvedInterfaceAvailability.usesNativeTabletInterface else { return }
    onMainThreadSync { NativeTabletGlass.start() }
    for (name, activate) in [
        (NativeTabletTabGlassHook.targetName, { NativeTabletTabGlassGroup().activate() }),
        (NativeTabletCompactTabHook.targetName, { NativeTabletCompactTabGroup().activate() }),
        (NativeTabletRegularTabHook.targetName, { NativeTabletRegularTabGroup().activate() }),
        (NativeTabletMiniStackHook.targetName, { NativeTabletMiniStackGroup().activate() }),
        (NativeTabletMiniGlassHook.targetName, { NativeTabletMiniGlassGroup().activate() })
    ] {
        guard let cls = NSClassFromString(name) as? UIView.Type,
              class_getInstanceMethod(cls, #selector(UIView.layoutSubviews)) != nil else { continue }
        activate()
    }
    for (name, activate) in [
        (NativeTabletNavigationHook.targetName, { NativeTabletNavigationGroup().activate() }),
        (NativeTabletSystemTabContainerHook.targetName, { NativeTabletSystemTabContainerGroup().activate() }),
        (NativeTabletCompactPlayerHook.targetName, { NativeTabletCompactPlayerGroup().activate() }),
        (NativeTabletPlayerContentHook.targetName, { NativeTabletPlayerContentGroup().activate() }),
        (NativeTabletMiniControllerHook.targetName, { NativeTabletMiniControllerGroup().activate() }),
        (NativeTabletMiniContainerHook.targetName, { NativeTabletMiniContainerGroup().activate() })
    ] {
        guard let cls = NSClassFromString(name) as? UIViewController.Type,
              class_getInstanceMethod(cls, #selector(UIViewController.viewDidLayoutSubviews)) != nil else { continue }
        activate()
    }
}

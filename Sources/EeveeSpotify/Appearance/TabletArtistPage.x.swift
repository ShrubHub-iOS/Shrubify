import Orion
import UIKit

struct TabletArtistPageHookGroup: HookGroup {}
struct TabletAlbumReadabilityGroup: HookGroup {}

class TabletAlbumReadabilityHook: ClassHook<UIView> {
    typealias Group = TabletAlbumReadabilityGroup
    static let targetName = "_TtC28CreativeWorkPlatform_PageKit24CreativeWorkTemplateView"

    func layoutSubviews() {
        orig.layoutSubviews()
        let page = target
        onMainThreadSync { TabletArtistPage.clearAlbumTopEdge(in: page) }
    }
}

class TabletArtistPageHook: ClassHook<UIView> {
    typealias Group = TabletArtistPageHookGroup
    static let targetName = "_TtC32CreativeWorkPlatform_TemplateKit12TemplateView"

    func layoutSubviews() {
        orig.layoutSubviews()
        let page = target
        onMainThreadSync { TabletArtistPage.update(page) }
    }
}

@MainActor
private enum TabletArtistPage {
    static func clearAlbumTopEdge(in page: UIView) {
        guard #available(iOS 26.0, *), page.window != nil, page.bounds.height > 240,
              let header = eeveeFindView(page, identifier: "CreativeWorkPlatform.Components.UI.CreativeWorkHeader", maxNodes: 140),
              let feed = eeveeOutermostScroll(from: header), feed.isDescendant(of: page) else { return }
        if !feed.topEdgeEffect.isHidden { feed.topEdgeEffect.isHidden = true }
        // A pane resize can leave the album at a large negative offset.
        // Correct it only when the header is visibly displaced and idle.
        guard !feed.isTracking, !feed.isDragging, !feed.isDecelerating,
              feed.contentOffset.y + feed.adjustedContentInset.top < -180,
              header.convert(header.bounds, to: page).minY > page.bounds.height * 0.45 else { return }
        feed.contentOffset.y = -feed.adjustedContentInset.top
    }

    static func update(_ page: UIView) {
        guard page.accessibilityIdentifier == "creator-page", page.window != nil,
              page.bounds.width > 240 else { return }
        var nodes = [page]
        var index = 0
        var feed: UIScrollView?
        var header: UIView?
        while index < nodes.count {
            let view = nodes[index]
            index += 1
            guard !view.isHidden else { continue }
            let frame = view.convert(view.bounds, to: page)
            if feed == nil, let scroll = view as? UIScrollView, frame.width >= page.bounds.width * 0.85,
               frame.height >= page.bounds.height * 0.6 {
                feed = scroll
                continue
            }
            let name = NSStringFromClass(type(of: view))
            if frame.width >= page.bounds.width * 0.8, (35...134).contains(frame.height),
               frame.minY <= page.safeAreaInsets.top + 16,
               view is UINavigationBar || name.contains("HeaderNavigationBar") {
                header = view
            }
            nodes.append(contentsOf: view.subviews.prefix(140 - nodes.count))
        }
        guard let feed else { return }
        let controller = WindowHelper.shared.viewController(for: page)
        var scrollBranch: UIView = feed
        while let parent = scrollBranch.superview, parent !== page { scrollBranch = parent }
        let host = header ?? page
        let identifier = "shrubify.artist.header.contrast"
        let scrim = host.subviews.first { $0.accessibilityIdentifier == identifier } ?? UIView()
        if scrim.superview == nil {
            scrim.accessibilityIdentifier = identifier
            scrim.isUserInteractionEnabled = false
            scrim.accessibilityElementsHidden = true
            scrim.backgroundColor = UIColor(white: 0.055, alpha: 0.96)
            if header != nil { host.insertSubview(scrim, at: 0) }
            else if scrollBranch.superview === page { page.insertSubview(scrim, aboveSubview: scrollBranch) }
        }
        let navigationBar: UINavigationBar? = controller?.navigationController?.navigationBar
        let pinnedBarBottom = navigationBar.map { $0.convert($0.bounds, to: page).maxY }
        scrim.frame = header?.bounds ?? CGRect(x: 0, y: 0, width: page.bounds.width,
                                                 height: min(110, max(48, pinnedBarBottom ?? 0)))
        scrim.isHidden = feed.contentOffset.y + feed.adjustedContentInset.top < 62
        // Reserve room to scroll the last artist sections above the floating dock.
        if NativeTabletGlass.isOnForCurrentDevice, ShrubifyLiquidGlass.isEnabled,
           feed.adjustedContentInset.bottom < 82 {
            var insets = feed.contentInset
            insets.bottom += 82 - feed.adjustedContentInset.bottom
            feed.contentInset = insets
        }
    }
}

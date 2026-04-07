import AppKit
import CoreGraphics

struct WindowSurface {
    let rect: CGRect
    let topEdgeY: CGFloat
    let windowID: CGWindowID
    let ownerName: String
}

class WindowTracker {
    private(set) var surfaces: [WindowSurface] = []
    private let excludedApps = Set(["WindowServer", "Dock", "TamaDesk"])

    func refresh() {
        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            return
        }

        surfaces = windowList.compactMap { info -> WindowSurface? in
            guard let boundsDict = info[kCGWindowBounds as String] as? [String: CGFloat],
                  let x = boundsDict["X"],
                  let y = boundsDict["Y"],
                  let w = boundsDict["Width"],
                  let h = boundsDict["Height"],
                  let windowID = info[kCGWindowNumber as String] as? CGWindowID,
                  let ownerName = info[kCGWindowOwnerName as String] as? String,
                  w > 100, h > 50
            else { return nil }

            if excludedApps.contains(ownerName) { return nil }

            let rect = CGRect(x: x, y: y, width: w, height: h)
            return WindowSurface(
                rect: rect,
                topEdgeY: rect.minY,
                windowID: windowID,
                ownerName: ownerName
            )
        }.sorted { $0.rect.minY < $1.rect.minY }
    }

    func surfaceBelow(point: CGPoint) -> WindowSurface? {
        surfaces
            .filter { surface in
                point.x >= surface.rect.minX &&
                point.x <= surface.rect.maxX &&
                surface.rect.minY > point.y
            }
            .min(by: { $0.rect.minY < $1.rect.minY })
    }

    func nearestSurface(to point: CGPoint) -> WindowSurface? {
        surfaces.min(by: {
            abs($0.topEdgeY - point.y) < abs($1.topEdgeY - point.y)
        })
    }

    var screenBottom: CGFloat {
        NSScreen.main?.frame.maxY ?? 900
    }
}

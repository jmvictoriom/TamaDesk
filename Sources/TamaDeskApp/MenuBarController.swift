import AppKit
import SwiftUI
import TamaDeskCore

class MenuBarController: NSObject {
    private var statusItem: NSStatusItem
    private let popover = NSPopover()
    let viewModel = PopoverViewModel()

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        super.init()

        if let button = statusItem.button {
            button.title = "🥚"
            button.action = #selector(togglePopover(_:))
            button.target = self
        }

        let hostingView = NSHostingView(rootView: PopoverView(viewModel: viewModel))
        let viewController = NSViewController()
        viewController.view = hostingView
        popover.contentViewController = viewController
        popover.behavior = .transient
    }

    func updateIcon(phase: Phase, isDepressed: Bool) {
        guard let button = statusItem.button else { return }
        if isDepressed {
            button.title = "😢"
            return
        }
        switch phase {
        case .egg: button.title = "🥚"
        case .baby: button.title = "🐣"
        case .juvenile: button.title = "🐱"
        case .adult: button.title = "🦊"
        }
    }

    @objc private func togglePopover(_ sender: Any?) {
        if popover.isShown {
            popover.close()
        } else if let button = statusItem.button {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
    }
}

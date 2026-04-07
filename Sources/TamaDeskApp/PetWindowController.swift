import AppKit
import SpriteKit

class PetWindowController {
    let window: NSWindow
    let skView: SKView
    let petScene: PetScene

    init() {
        guard let screen = NSScreen.main else {
            fatalError("No screen available")
        }

        window = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        window.level = .floating
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = false
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        window.isReleasedWhenClosed = false

        skView = SKView(frame: screen.frame)
        skView.allowsTransparency = true
        skView.wantsLayer = true
        skView.layer?.backgroundColor = CGColor.clear
        window.contentView = skView

        petScene = PetScene(size: screen.frame.size)
        petScene.backgroundColor = .clear
        skView.presentScene(petScene)

        window.contentView?.wantsLayer = true
    }

    func show() {
        window.orderFront(nil)
    }

    func hide() {
        window.orderOut(nil)
    }
}

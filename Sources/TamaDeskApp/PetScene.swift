import SpriteKit
import TamaDeskCore

class PetScene: SKScene {
    let pet = PetSpriteNode()
    private var windowTracker = WindowTracker()
    private var velocity: CGFloat = 0
    private var walkSpeed: CGFloat = 40
    private var currentSurface: WindowSurface?
    private var surfaceRefreshTimer: TimeInterval = 0

    private var behaviorState: BehaviorStateType = .idle {
        didSet {
            if oldValue != behaviorState {
                pet.clearEffects()
                pet.playAnimation(behaviorState)
                if behaviorState == .walk {
                    velocity = walkSpeed * (Bool.random() ? 1 : -1)
                    pet.setWalkDirection(velocity > 0 ? 1 : -1)
                } else {
                    velocity = 0
                }
            }
        }
    }

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        scaleMode = .resizeFill
        addChild(pet)

        pet.position = CGPoint(x: size.width / 2, y: 50)
        windowTracker.refresh()
        snapToNearestSurface()
    }

    override func update(_ currentTime: TimeInterval) {
        surfaceRefreshTimer += 1.0 / 60.0
        if surfaceRefreshTimer > 2.0 {
            windowTracker.refresh()
            surfaceRefreshTimer = 0
        }

        guard behaviorState == .walk else { return }

        pet.position.x += velocity / 60.0

        if let surface = currentSurface {
            let minX = surface.rect.minX + 32
            let maxX = surface.rect.maxX - 32
            if pet.position.x <= minX || pet.position.x >= maxX {
                velocity *= -1
                pet.setWalkDirection(velocity > 0 ? 1 : -1)
                pet.position.x = max(minX, min(maxX, pet.position.x))
            }
        } else {
            let minX: CGFloat = 32
            let maxX = size.width - 32
            if pet.position.x <= minX || pet.position.x >= maxX {
                velocity *= -1
                pet.setWalkDirection(velocity > 0 ? 1 : -1)
            }
        }
    }

    // MARK: - Surface Management

    private func snapToNearestSurface() {
        guard let screenHeight = NSScreen.main?.frame.height else { return }

        if let surface = windowTracker.surfaces.first {
            currentSurface = surface
            let spriteY = screenHeight - surface.rect.minY
            pet.position.y = spriteY
            pet.position.x = surface.rect.midX
        } else {
            pet.position.y = 50
            currentSurface = nil
        }
    }

    func updateBehavior(_ state: BehaviorStateType) {
        behaviorState = state
    }

    func updateWalkSpeed(energy: Double) {
        walkSpeed = CGFloat(30 + energy * 0.3)
    }

    func updatePhase(_ phase: Phase) {
        pet.updatePhase(phase)
    }

    // MARK: - Click Detection

    override func mouseDown(with event: NSEvent) {
        let location = event.location(in: self)
        if pet.contains(location) {
            NotificationCenter.default.post(name: .petClicked, object: nil)
        }
    }
}

extension Notification.Name {
    static let petClicked = Notification.Name("petClicked")
}

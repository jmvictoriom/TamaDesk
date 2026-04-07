import SpriteKit
import TamaDeskCore

class PetSpriteNode: SKSpriteNode {
    private var currentPhase: Phase = .egg
    private var currentAnimation: BehaviorStateType = .idle
    private var walkDirection: CGFloat = 1

    init() {
        let texture = PlaceholderSprites.texture(for: .egg, frame: 0)
        super.init(texture: texture, color: .clear, size: CGSize(width: 64, height: 64))
        self.name = "pet"
    }

    required init?(coder: NSCoder) { fatalError("Not implemented") }

    func updatePhase(_ phase: Phase) {
        currentPhase = phase
        playAnimation(currentAnimation)
    }

    func playAnimation(_ state: BehaviorStateType) {
        currentAnimation = state
        removeAllActions()

        switch state {
        case .idle:
            playIdleAnimation()
        case .walk:
            playWalkAnimation()
        case .sleep:
            playSleepAnimation()
        case .eat:
            playEatAnimation()
        case .play:
            playPlayAnimation()
        case .celebrate:
            playCelebrateAnimation()
        case .beg:
            playBegAnimation()
        }
    }

    func setWalkDirection(_ direction: CGFloat) {
        walkDirection = direction
        xScale = abs(xScale) * (direction < 0 ? -1 : 1)
    }

    // MARK: - Animations

    private func playIdleAnimation() {
        let textures = (0..<4).map { PlaceholderSprites.texture(for: currentPhase, frame: $0) }
        let animate = SKAction.animate(with: textures, timePerFrame: 0.5)
        run(SKAction.repeatForever(animate))
    }

    private func playWalkAnimation() {
        let textures = PlaceholderSprites.walkTextures(for: currentPhase)
        let animate = SKAction.animate(with: textures, timePerFrame: 0.15)
        run(SKAction.repeatForever(animate))
    }

    private func playSleepAnimation() {
        let textures = (0..<3).map { PlaceholderSprites.texture(for: currentPhase, frame: $0) }
        let animate = SKAction.animate(with: textures, timePerFrame: 1.0)
        let breathe = SKAction.sequence([
            SKAction.scale(to: 0.95, duration: 1.0),
            SKAction.scale(to: 1.0, duration: 1.0),
        ])
        run(SKAction.repeatForever(SKAction.group([animate, breathe])))
        if childNode(withName: "zzz") == nil {
            let zzz = SKLabelNode(text: "💤")
            zzz.name = "zzz"
            zzz.fontSize = 16
            zzz.position = CGPoint(x: 20, y: 30)
            let float = SKAction.repeatForever(SKAction.sequence([
                SKAction.moveBy(x: 0, y: 8, duration: 1),
                SKAction.moveBy(x: 0, y: -8, duration: 1),
            ]))
            zzz.run(float)
            addChild(zzz)
        }
    }

    private func playEatAnimation() {
        let bounce = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.15),
        ])
        run(SKAction.repeat(bounce, count: 5)) {
            self.spawnEmoji("❤️", offset: CGPoint(x: 0, y: 40))
        }
    }

    private func playPlayAnimation() {
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 15, duration: 0.2),
            SKAction.moveBy(x: 0, y: -15, duration: 0.2),
        ])
        let spin = SKAction.rotate(byAngle: .pi * 2, duration: 0.4)
        run(SKAction.repeat(SKAction.group([jump, spin]), count: 3))
    }

    private func playCelebrateAnimation() {
        let jump = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 20, duration: 0.15),
            SKAction.moveBy(x: 0, y: -20, duration: 0.15),
        ])
        run(SKAction.repeat(jump, count: 4)) {
            self.spawnEmoji("⭐", offset: CGPoint(x: -15, y: 35))
            self.spawnEmoji("✨", offset: CGPoint(x: 15, y: 40))
        }
    }

    private func playBegAnimation() {
        let wobble = SKAction.sequence([
            SKAction.rotate(toAngle: 0.1, duration: 0.3),
            SKAction.rotate(toAngle: -0.1, duration: 0.3),
        ])
        run(SKAction.repeatForever(wobble))
        spawnEmoji("💧", offset: CGPoint(x: 20, y: 25))
    }

    // MARK: - Effects

    private func spawnEmoji(_ emoji: String, offset: CGPoint) {
        let label = SKLabelNode(text: emoji)
        label.fontSize = 20
        label.position = offset
        addChild(label)
        let floatUp = SKAction.moveBy(x: 0, y: 30, duration: 1.0)
        let fadeOut = SKAction.fadeOut(withDuration: 1.0)
        label.run(SKAction.group([floatUp, fadeOut])) {
            label.removeFromParent()
        }
    }

    func clearEffects() {
        childNode(withName: "zzz")?.removeFromParent()
    }
}

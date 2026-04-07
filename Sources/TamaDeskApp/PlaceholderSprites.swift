import AppKit
import SpriteKit
import TamaDeskCore

enum PlaceholderSprites {
    static let spriteSize = CGSize(width: 128, height: 128)

    static func texture(for phase: Phase, frame: Int = 0) -> SKTexture {
        let image = NSImage(size: spriteSize, flipped: false) { rect in
            let ctx = NSGraphicsContext.current!.cgContext
            switch phase {
            case .egg:
                Self.drawEgg(ctx: ctx, rect: rect, frame: frame)
            case .baby:
                Self.drawBaby(ctx: ctx, rect: rect, frame: frame)
            case .juvenile:
                Self.drawJuvenile(ctx: ctx, rect: rect, frame: frame)
            case .adult:
                Self.drawKitsune(ctx: ctx, rect: rect, frame: frame)
            }
            return true
        }
        return SKTexture(image: image)
    }

    static func walkTextures(for phase: Phase, frameCount: Int = 6) -> [SKTexture] {
        (0..<frameCount).map { texture(for: phase, frame: $0) }
    }

    // MARK: - Drawing

    private static func drawEgg(ctx: CGContext, rect: CGRect, frame: Int) {
        let bounce = sin(Double(frame) * 0.5) * 4
        let body = CGRect(x: 34, y: 20 + bounce, width: 60, height: 80)
        ctx.setFillColor(NSColor(red: 1.0, green: 0.96, blue: 0.88, alpha: 1).cgColor)
        ctx.fillEllipse(in: body)
        ctx.setStrokeColor(NSColor(red: 0.85, green: 0.78, blue: 0.65, alpha: 1).cgColor)
        ctx.setLineWidth(2)
        ctx.strokeEllipse(in: body)
        ctx.setStrokeColor(NSColor(red: 0.7, green: 0.65, blue: 0.55, alpha: 1).cgColor)
        ctx.move(to: CGPoint(x: 44, y: 60 + bounce))
        ctx.addLine(to: CGPoint(x: 54, y: 55 + bounce))
        ctx.addLine(to: CGPoint(x: 48, y: 50 + bounce))
        ctx.strokePath()
    }

    private static func drawBaby(ctx: CGContext, rect: CGRect, frame: Int) {
        let wobble = sin(Double(frame) * 0.8) * 3
        let body = CGRect(x: 38 + wobble, y: 30, width: 52, height: 52)
        ctx.setFillColor(NSColor(red: 1.0, green: 0.82, blue: 0.86, alpha: 1).cgColor)
        ctx.fillEllipse(in: body)
        ctx.setStrokeColor(NSColor(red: 0.9, green: 0.7, blue: 0.75, alpha: 1).cgColor)
        ctx.setLineWidth(2)
        ctx.strokeEllipse(in: body)
        ctx.setFillColor(NSColor.black.cgColor)
        ctx.fillEllipse(in: CGRect(x: 52 + wobble, y: 58, width: 6, height: 6))
        ctx.fillEllipse(in: CGRect(x: 70 + wobble, y: 58, width: 6, height: 6))
        ctx.setStrokeColor(NSColor(red: 0.4, green: 0.2, blue: 0.2, alpha: 1).cgColor)
        ctx.setLineWidth(1.5)
        ctx.addArc(center: CGPoint(x: 64 + wobble, y: 50), radius: 6, startAngle: .pi * 0.2, endAngle: .pi * 0.8, clockwise: true)
        ctx.strokePath()
        ctx.setFillColor(NSColor(red: 1.0, green: 0.6, blue: 0.6, alpha: 0.4).cgColor)
        ctx.fillEllipse(in: CGRect(x: 44 + wobble, y: 48, width: 10, height: 6))
        ctx.fillEllipse(in: CGRect(x: 74 + wobble, y: 48, width: 10, height: 6))
    }

    private static func drawJuvenile(ctx: CGContext, rect: CGRect, frame: Int) {
        let hop = max(0, sin(Double(frame) * 1.2)) * 6
        let body = CGRect(x: 30, y: 20 + hop, width: 68, height: 64)
        ctx.setFillColor(NSColor(red: 1.0, green: 0.85, blue: 0.7, alpha: 1).cgColor)
        ctx.fillEllipse(in: body)
        ctx.setStrokeColor(NSColor(red: 0.9, green: 0.7, blue: 0.55, alpha: 1).cgColor)
        ctx.setLineWidth(2)
        ctx.strokeEllipse(in: body)
        let earColor = NSColor(red: 1.0, green: 0.75, blue: 0.6, alpha: 1).cgColor
        ctx.setFillColor(earColor)
        ctx.move(to: CGPoint(x: 38, y: 80 + hop))
        ctx.addLine(to: CGPoint(x: 30, y: 100 + hop))
        ctx.addLine(to: CGPoint(x: 48, y: 84 + hop))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: 90, y: 80 + hop))
        ctx.addLine(to: CGPoint(x: 98, y: 100 + hop))
        ctx.addLine(to: CGPoint(x: 80, y: 84 + hop))
        ctx.closePath()
        ctx.fillPath()
        ctx.setFillColor(NSColor.black.cgColor)
        ctx.fillEllipse(in: CGRect(x: 46, y: 54 + hop, width: 8, height: 10))
        ctx.fillEllipse(in: CGRect(x: 74, y: 54 + hop, width: 8, height: 10))
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: CGRect(x: 48, y: 58 + hop, width: 3, height: 3))
        ctx.fillEllipse(in: CGRect(x: 76, y: 58 + hop, width: 3, height: 3))
        ctx.setStrokeColor(NSColor(red: 0.4, green: 0.2, blue: 0.2, alpha: 1).cgColor)
        ctx.setLineWidth(2)
        ctx.addArc(center: CGPoint(x: 64, y: 44 + hop), radius: 8, startAngle: .pi * 0.15, endAngle: .pi * 0.85, clockwise: true)
        ctx.strokePath()
    }

    private static func drawKitsune(ctx: CGContext, rect: CGRect, frame: Int) {
        let sway = sin(Double(frame) * 0.6) * 2
        let bodyColor = NSColor(red: 1.0, green: 0.65, blue: 0.3, alpha: 1)
        ctx.setFillColor(bodyColor.cgColor)
        let body = CGRect(x: 28 + sway, y: 16, width: 72, height: 68)
        ctx.fillEllipse(in: body)
        ctx.setFillColor(NSColor(red: 1.0, green: 0.95, blue: 0.9, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: 42 + sway, y: 18, width: 44, height: 40))
        ctx.setFillColor(bodyColor.cgColor)
        ctx.move(to: CGPoint(x: 36 + sway, y: 80))
        ctx.addLine(to: CGPoint(x: 26 + sway, y: 110))
        ctx.addLine(to: CGPoint(x: 50 + sway, y: 84))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: 92 + sway, y: 80))
        ctx.addLine(to: CGPoint(x: 102 + sway, y: 110))
        ctx.addLine(to: CGPoint(x: 78 + sway, y: 84))
        ctx.closePath()
        ctx.fillPath()
        ctx.setFillColor(NSColor(red: 1.0, green: 0.75, blue: 0.8, alpha: 1).cgColor)
        ctx.move(to: CGPoint(x: 38 + sway, y: 82))
        ctx.addLine(to: CGPoint(x: 31 + sway, y: 104))
        ctx.addLine(to: CGPoint(x: 48 + sway, y: 84))
        ctx.closePath()
        ctx.fillPath()
        ctx.move(to: CGPoint(x: 90 + sway, y: 82))
        ctx.addLine(to: CGPoint(x: 97 + sway, y: 104))
        ctx.addLine(to: CGPoint(x: 80 + sway, y: 84))
        ctx.closePath()
        ctx.fillPath()
        ctx.setFillColor(NSColor(red: 0.2, green: 0.15, blue: 0.1, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: 44 + sway, y: 56, width: 10, height: 12))
        ctx.fillEllipse(in: CGRect(x: 74 + sway, y: 56, width: 10, height: 12))
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: CGRect(x: 47 + sway, y: 61, width: 4, height: 4))
        ctx.fillEllipse(in: CGRect(x: 77 + sway, y: 61, width: 4, height: 4))
        ctx.setFillColor(NSColor(red: 0.2, green: 0.15, blue: 0.1, alpha: 1).cgColor)
        ctx.fillEllipse(in: CGRect(x: 60 + sway, y: 50, width: 8, height: 5))
        ctx.setFillColor(bodyColor.cgColor)
        ctx.fillEllipse(in: CGRect(x: 90 + sway, y: 10, width: 30, height: 24))
        ctx.setFillColor(NSColor.white.cgColor)
        ctx.fillEllipse(in: CGRect(x: 100 + sway, y: 12, width: 16, height: 14))
    }
}

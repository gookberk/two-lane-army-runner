import SceneKit
import UIKit

final class ArmyController {
    let root = SCNNode()
    private var soldiers: [SCNNode] = []
    private let template: SCNNode
    private var badge: SCNNode
    private var time: Float = 0

    init() {
        template = MeshFactory.soldier(tint: Palette.coral)
        template.isHidden = true
        root.addChildNode(template)
        badge = BadgeFactory.make(text: "\(GameConfig.startArmy)", fill: Palette.cream, ink: Palette.ink)
        badge.position = SCNVector3(0, 1.45, 0.1)
        root.addChildNode(badge)
        setCount(GameConfig.startArmy)
    }

    func reset() {
        setCount(GameConfig.startArmy)
        root.position = SCNVector3(GameConfig.laneX[0], 0, 0)
        root.eulerAngles = SCNVector3Zero
    }

    func setCount(_ count: Int) {
        let visible = min(max(count, 0), GameConfig.maxVisibleSoldiers)
        while soldiers.count < visible {
            let clone = template.clone()
            clone.isHidden = false
            clone.position = SCNVector3(0, 0, -Float(soldiers.count) * 0.2)
            root.addChildNode(clone)
            soldiers.append(clone)
        }
        while soldiers.count > visible {
            soldiers.removeLast().removeFromParentNode()
        }
        let slots = formation(count: visible)
        for (i, node) in soldiers.enumerated() {
            node.position = slots[i]
        }
        refreshBadge(count)
    }

    func tick(dt: Float, running: Bool) {
        time += dt
        for (i, node) in soldiers.enumerated() {
            let bob = sinf(time * 14 + Float(i) * 0.7) * (running ? 0.045 : 0.02)
            node.position.y = bob
            if let body = node.childNode(withName: "body", recursively: true) {
                body.scale.y = 1.14 + (running ? 0.06 * sinf(time * 14 + Float(i)) : 0)
            }
        }
        badge.position.y = 1.45 + sinf(time * 3) * 0.03
    }

    func popOut(at indexHint: Int = 0) {
        guard let node = soldiers.last else { return }
        let puff = node.clone()
        puff.position = node.convertPosition(SCNVector3Zero, to: root.parent)
        root.parent?.addChildNode(puff)
        let dx = Float.random(in: -1.4...1.4)
        let dz = Float.random(in: -0.4...0.8)
        puff.runAction(.sequence([
            .group([
                .moveBy(x: CGFloat(dx), y: 0.8, z: CGFloat(dz), duration: 0.35),
                .fadeOut(duration: 0.35),
                .scale(to: 0.2, duration: 0.35)
            ]),
            .removeFromParentNode()
        ]))
    }

    func squash() {
        root.runAction(.sequence([
            .scale(to: 0.65, duration: 0.12),
            .scale(to: 0.2, duration: 0.28)
        ]))
        for node in soldiers {
            node.runAction(.moveBy(x: CGFloat.random(in: -0.8...0.8), y: 0.1, z: CGFloat.random(in: -0.6...0.3), duration: 0.3))
        }
    }

    func restoreScale() {
        root.scale = SCNVector3(1, 1, 1)
        root.removeAllActions()
    }

    private func refreshBadge(_ count: Int) {
        badge.removeFromParentNode()
        badge = BadgeFactory.make(text: "\(count)", fill: Palette.cream, ink: Palette.ink)
        badge.position = SCNVector3(0, 1.45, 0.1)
        root.addChildNode(badge)
    }

    private func formation(count: Int) -> [SCNVector3] {
        guard count > 0 else { return [] }
        let cols = count <= 6 ? 3 : 4
        var slots: [SCNVector3] = []
        for i in 0..<count {
            let row = i / cols
            let col = i % cols
            let colsInRow = min(cols, count - row * cols)
            let x = (Float(col) - Float(colsInRow - 1) / 2) * GameConfig.formationColSpacing
            let z = -Float(row) * GameConfig.formationRowSpacing
            slots.append(SCNVector3(x, 0, z))
        }
        return slots
    }
}

import SceneKit
import UIKit

enum MeshFactory {
    static func soldier(tint: UIColor, visorColor: UIColor = Palette.visor) -> SCNNode {
        let root = SCNNode()
        root.name = "soldier"

        let bodyGeom = SCNSphere(radius: 0.20)
        bodyGeom.segmentCount = 7
        let body = SCNNode(geometry: bodyGeom)
        body.name = "body"
        body.scale = SCNVector3(0.84, 1.14, 0.74)
        body.position = SCNVector3(0, 0.30, 0)
        body.geometry?.firstMaterial = Mat.plastic(tint)

        let headGeom = SCNSphere(radius: 0.125)
        headGeom.segmentCount = 7
        let head = SCNNode(geometry: headGeom)
        head.position = SCNVector3(0, 0.52, 0)
        head.geometry?.firstMaterial = Mat.plastic(tint)

        let visorGeom = SCNBox(width: 0.16, height: 0.07, length: 0.07, chamferRadius: 0.018)
        let visor = SCNNode(geometry: visorGeom)
        visor.position = SCNVector3(0, 0.53, 0.10)
        visor.geometry?.firstMaterial = Mat.plastic(visorColor, roughness: 0.12, metal: 0.65)

        let rim = SCNSphere(radius: 0.128)
        rim.segmentCount = 7
        let rimNode = SCNNode(geometry: rim)
        rimNode.position = SCNVector3(0, 0.52, 0)
        rimNode.scale = SCNVector3(1.04, 1.04, 1.04)
        let rimMat = Mat.plastic(Palette.rim, roughness: 0.3, metal: 0.1)
        rimMat.transparency = 0.82
        rimNode.geometry?.firstMaterial = rimMat

        for x in [-0.075, 0.075] as [Float] {
            let legGeom = SCNSphere(radius: 0.07)
            legGeom.segmentCount = 6
            let leg = SCNNode(geometry: legGeom)
            leg.scale = SCNVector3(0.82, 1.35, 0.82)
            leg.position = SCNVector3(x, 0.10, 0)
            leg.geometry?.firstMaterial = Mat.plastic(tint)
            root.addChildNode(leg)
        }

        root.addChildNode(body)
        root.addChildNode(head)
        root.addChildNode(visor)
        return root
    }

    static func crate(size: Float = 0.62) -> SCNNode {
        let box = SCNBox(
            width: CGFloat(size),
            height: CGFloat(size),
            length: CGFloat(size),
            chamferRadius: CGFloat(size) * 0.16
        )
        box.firstMaterial = Mat.plastic(Palette.coral, roughness: 0.38, metal: 0.05)
        let node = SCNNode(geometry: box)
        node.name = "crate"
        return node
    }

    static func barrierStack() -> SCNNode {
        let root = SCNNode()
        root.name = "barrier"
        let offsets: [(Float, Float, Float)] = [
            (-0.34, 0.32, -0.34), (0.34, 0.32, -0.34),
            (-0.34, 0.32, 0.34), (0.34, 0.32, 0.34),
            (-0.34, 0.94, -0.34), (0.34, 0.94, -0.34),
            (-0.34, 0.94, 0.34), (0.34, 0.94, 0.34)
        ]
        for (x, y, z) in offsets {
            let c = crate()
            c.position = SCNVector3(x, y, z)
            root.addChildNode(c)
        }
        return root
    }

    static func spikes() -> SCNNode {
        let root = SCNNode()
        root.name = "spikes"
        let base = SCNBox(width: 1.8, height: 0.08, length: 0.7, chamferRadius: 0.03)
        base.firstMaterial = Mat.plastic(Palette.ink)
        let baseNode = SCNNode(geometry: base)
        baseNode.position = SCNVector3(0, 0.04, 0)
        root.addChildNode(baseNode)
        for i in 0..<5 {
            let cone = SCNCone(topRadius: 0.01, bottomRadius: 0.11, height: 0.55)
            cone.radialSegmentCount = 6
            cone.firstMaterial = Mat.glow(Palette.spike, amount: 0.35)
            let n = SCNNode(geometry: cone)
            n.position = SCNVector3(Float(i) * 0.34 - 0.68, 0.34, 0)
            root.addChildNode(n)
        }
        return root
    }

    static func pit() -> SCNNode {
        let root = SCNNode()
        root.name = "pit"
        let well = SCNBox(width: 2.4, height: 0.9, length: 2.6, chamferRadius: 0.04)
        well.firstMaterial = Mat.plastic(UIColor.black)
        let wellNode = SCNNode(geometry: well)
        wellNode.position = SCNVector3(0, -0.42, 0)
        root.addChildNode(wellNode)

        let rim = SCNBox(width: 2.55, height: 0.08, length: 2.75, chamferRadius: 0.03)
        rim.firstMaterial = Mat.glow(Palette.teal, amount: 0.7)
        let rimNode = SCNNode(geometry: rim)
        rimNode.position = SCNVector3(0, 0.03, 0)
        root.addChildNode(rimNode)
        return root
    }

    static func goldOrb() -> SCNNode {
        let root = SCNNode()
        root.name = "orb"
        let sphere = SCNSphere(radius: 0.32)
        sphere.segmentCount = 16
        sphere.firstMaterial = Mat.glow(Palette.gold, amount: 0.9)
        let ball = SCNNode(geometry: sphere)
        ball.position = SCNVector3(0, 0.55, 0)
        root.addChildNode(ball)

        let halo = SCNSphere(radius: 0.42)
        halo.segmentCount = 12
        let haloMat = Mat.glow(Palette.gold, amount: 0.4)
        haloMat.transparency = 0.72
        halo.firstMaterial = haloMat
        let haloNode = SCNNode(geometry: halo)
        haloNode.position = SCNVector3(0, 0.55, 0)
        root.addChildNode(haloNode)

        let pulse = SCNAction.repeatForever(
            SCNAction.sequence([
                SCNAction.scale(to: 1.08, duration: 0.45),
                SCNAction.scale(to: 0.94, duration: 0.45)
            ])
        )
        ball.runAction(pulse)
        return root
    }

    static func gate(count: Int) -> SCNNode {
        let root = SCNNode()
        root.name = "gate"
        for x in [-3.4, 3.4] as [Float] {
            let pillar = SCNBox(width: 0.42, height: 3.2, length: 0.42, chamferRadius: 0.08)
            pillar.firstMaterial = Mat.glow(Palette.violet, amount: 0.35)
            let p = SCNNode(geometry: pillar)
            p.position = SCNVector3(x, 1.6, 0)
            root.addChildNode(p)
        }
        let lintel = SCNBox(width: 7.2, height: 0.36, length: 0.42, chamferRadius: 0.08)
        lintel.firstMaterial = Mat.glow(Palette.violet, amount: 0.4)
        let l = SCNNode(geometry: lintel)
        l.position = SCNVector3(0, 3.25, 0)
        root.addChildNode(l)
        let badge = BadgeFactory.make(text: "\(count)", fill: Palette.cream, ink: Palette.violet)
        badge.position = SCNVector3(0, 2.55, 0.3)
        badge.scale = SCNVector3(1.3, 1.3, 1.3)
        root.addChildNode(badge)
        return root
    }

    static func pickupCapsule(value: Int) -> SCNNode {
        let root = SCNNode()
        root.name = "pickup"
        let mini = soldier(tint: Palette.pickupGreen)
        mini.scale = SCNVector3(1.15, 1.15, 1.15)
        mini.position = SCNVector3(0, 0.05, 0)
        root.addChildNode(mini)
        let badge = BadgeFactory.make(text: "+\(value)", fill: Palette.cream, ink: UIColor(hex: 0x1B8F5A))
        badge.position = SCNVector3(0, 1.15, 0)
        root.addChildNode(badge)
        let hover = SCNAction.repeatForever(
            SCNAction.sequence([
                SCNAction.moveBy(x: 0, y: 0.12, z: 0, duration: 0.55),
                SCNAction.moveBy(x: 0, y: -0.12, z: 0, duration: 0.55)
            ])
        )
        mini.runAction(hover)
        return root
    }

    static func enemySquad(count: Int) -> SCNNode {
        let root = SCNNode()
        root.name = "enemy"
        let shown = min(count, 12)
        let cols = 3
        for i in 0..<shown {
            let row = i / cols
            let col = i % cols
            let n = soldier(tint: Palette.violet)
            n.eulerAngles.y = .pi
            let x = (Float(col) - 1) * 0.42
            let z = Float(row) * 0.44
            n.position = SCNVector3(x, 0, z)
            root.addChildNode(n)
        }
        let badge = BadgeFactory.make(text: "\(count)", fill: Palette.cream, ink: Palette.ink)
        badge.position = SCNVector3(0, 1.35, 0.2)
        root.addChildNode(badge)
        return root
    }

    static func building(height: Float, width: Float, depth: Float) -> SCNNode {
        let box = SCNBox(
            width: CGFloat(width),
            height: CGFloat(height),
            length: CGFloat(depth),
            chamferRadius: 0.06
        )
        box.firstMaterial = Mat.plastic(Bool.random() ? Palette.building : Palette.buildingHi, roughness: 0.7)
        let node = SCNNode(geometry: box)
        node.position = SCNVector3(0, height / 2, 0)
        let windows = Int(height / 1.6)
        let cols = 2
        for r in 0..<windows {
            for c in 0..<cols {
                if Float.random(in: 0...1) < 0.35 { continue }
                let w = SCNBox(width: 0.18, height: 0.22, length: 0.04, chamferRadius: 0.01)
                w.firstMaterial = Mat.glow(Palette.windowGlow, amount: 0.5)
                let n = SCNNode(geometry: w)
                let x = (Float(c) - 0.5) * 0.55
                n.position = SCNVector3(x, Float(r) * 1.5 - height / 2 + 1.2, depth / 2 + 0.02)
                node.addChildNode(n)
            }
        }
        return node
    }
}

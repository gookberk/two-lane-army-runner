import SceneKit
import UIKit

final class WorldBuilder {
    let root = SCNNode()
    private var segments: [SCNNode] = []
    private var buildings: [SCNNode] = []

    func build(into scene: SCNScene) {
        scene.background.contents = Palette.navy
        scene.fogStartDistance = 36
        scene.fogEndDistance = 88
        scene.fogDensityExponent = 1.4
        scene.fogColor = Palette.navy
        scene.rootNode.addChildNode(root)

        addLights(to: scene)
        addGround()
        addRoadSegments()
        addCity()
        addHorizon()
    }

    private func addLights(to scene: SCNScene) {
        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.color = UIColor(hex: 0x4A5A78)
        ambient.light?.intensity = 380
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .directional
        key.light?.color = UIColor.white
        key.light?.intensity = 750
        key.light?.castsShadow = true
        key.light?.shadowMode = .deferred
        key.light?.shadowColor = UIColor(white: 0, alpha: 0.35)
        key.light?.shadowSampleCount = 4
        key.eulerAngles = SCNVector3(-0.85, 0.35, 0)
        key.name = "keyLight"
        scene.rootNode.addChildNode(key)

        let rim = SCNNode()
        rim.light = SCNLight()
        rim.light?.type = .directional
        rim.light?.color = Palette.rim
        rim.light?.intensity = 420
        rim.eulerAngles = SCNVector3(-0.2, .pi + 0.4, 0)
        scene.rootNode.addChildNode(rim)

        let fill = SCNNode()
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.color = Palette.teal
        fill.light?.intensity = 160
        fill.eulerAngles = SCNVector3(-1.2, 0, 0)
        scene.rootNode.addChildNode(fill)
    }

    private func addGround() {
        let ground = SCNFloor()
        ground.reflectivity = 0
        ground.firstMaterial = Mat.plastic(Palette.navy, roughness: 0.95)
        let node = SCNNode(geometry: ground)
        node.position = SCNVector3(0, -0.02, 0)
        root.addChildNode(node)
    }

    private func addRoadSegments() {
        for i in 0..<GameConfig.segmentCount {
            let seg = makeSegment()
            let z = Float(i) * GameConfig.segmentLength
            seg.position = SCNVector3(0, 0, z)
            root.addChildNode(seg)
            segments.append(seg)
        }
    }

    private func makeSegment() -> SCNNode {
        let seg = SCNNode()
        let length = CGFloat(GameConfig.segmentLength)
        let road = SCNBox(width: 7.4, height: 0.08, length: length, chamferRadius: 0)
        road.firstMaterial = Mat.asphalt()
        let roadNode = SCNNode(geometry: road)
        roadNode.position = SCNVector3(0, 0, 0)
        seg.addChildNode(roadNode)

        let stripXs: [Float] = [-3.55, -0.32, 0.32, 3.55]
        for x in stripXs {
            let strip = SCNBox(width: 0.08, height: 0.04, length: length, chamferRadius: 0.01)
            strip.firstMaterial = Mat.glow(Palette.teal, amount: 0.85)
            let n = SCNNode(geometry: strip)
            n.position = SCNVector3(x, 0.06, 0)
            seg.addChildNode(n)
        }

        let dashCount = 6
        let dashLen: Float = 1.6
        for lane in GameConfig.laneX {
            for d in 0..<dashCount {
                let dash = SCNBox(width: 0.08, height: 0.03, length: CGFloat(dashLen), chamferRadius: 0.01)
                dash.firstMaterial = Mat.plastic(UIColor(white: 0.85, alpha: 0.55), roughness: 0.6)
                let n = SCNNode(geometry: dash)
                let localZ = -GameConfig.segmentLength / 2 + 2 + Float(d) * 3.8
                n.position = SCNVector3(lane, 0.055, localZ)
                seg.addChildNode(n)
            }
        }
        return seg
    }

    private func addCity() {
        for i in 0..<18 {
            for side in [-1, 1] {
                let h = Float.random(in: 5...20)
                let w = Float.random(in: 1.8...3.4)
                let d = Float.random(in: 1.6...3.2)
                let b = MeshFactory.building(height: h, width: w, depth: d)
                let z = Float(i) * 12 + Float.random(in: -2...2)
                let x = Float(side) * Float.random(in: 8.5...13.5)
                b.position = SCNVector3(x, 0, z)
                b.eulerAngles.y = Float.random(in: -0.05...0.05)
                root.addChildNode(b)
                buildings.append(b)
            }
        }
    }

    private func addHorizon() {
        for i in 0..<16 {
            let h = Float.random(in: 8...26)
            let box = SCNBox(width: CGFloat.random(in: 2...4), height: CGFloat(h), length: 2.2, chamferRadius: 0.05)
            box.firstMaterial = Mat.plastic(Palette.building, roughness: 0.9)
            let n = SCNNode(geometry: box)
            n.position = SCNVector3(Float(i) * 5.5 - 40, h / 2, 110)
            root.addChildNode(n)
        }
    }

    func recycle(aroundZ playerZ: Float) {
        let len = GameConfig.segmentLength
        let span = len * Float(GameConfig.segmentCount)
        for seg in segments {
            if seg.position.z + len / 2 < playerZ - GameConfig.recycleBehind {
                seg.position.z += span
            }
        }
        for b in buildings {
            if b.position.z < playerZ - 18 {
                b.position.z += 18 * 12
            }
        }
    }
}

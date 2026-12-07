import SceneKit
import UIKit

final class WorldEntity {
    enum Kind {
        case barrier, pit, spikes, soldiers, strength, enemy, gate
    }

    let kind: Kind
    let lane: Int
    let value: Int
    let node: SCNNode
    var consumed = false

    init(kind: Kind, lane: Int, value: Int, node: SCNNode) {
        self.kind = kind
        self.lane = lane
        self.value = value
        self.node = node
    }

    var coversLane: (Int) -> Bool {
        { test in self.lane == -1 || self.lane == test }
    }
}

final class GameEngine: NSObject, SCNSceneRendererDelegate {
    let scene = SCNScene()
    let cameraNode = SCNNode()
    let model: GameModel
    let audio = AudioController()

    private let world = WorldBuilder()
    private let army = ArmyController()
    private let spawner = SpawnDirector()
    private let entitiesRoot = SCNNode()
    private var entities: [WorldEntity] = []
    private var lastTime: TimeInterval?
    private var playerZ: Float = 0
    private var lane: Int = 0
    private var laneX: Float = GameConfig.laneX[0]
    private var swapFrom: Float = GameConfig.laneX[0]
    private var swapTo: Float = GameConfig.laneX[0]
    private var swapElapsed: TimeInterval = 1
    private var pendingLane: Int?
    private var pendingAt: TimeInterval = 0
    private var now: TimeInterval = 0
    private var countdownAcc: TimeInterval = 0
    private var strengthTime: TimeInterval = 0
    private var strengthMult: Float = 1
    private var armyCount = GameConfig.startArmy
    private var peakArmy = GameConfig.startArmy
    private var distance: Float = 0
    private var speed: Float = GameConfig.baseSpeed
    private var punch: Float = 0
    private var camZoom: Float = 0
    private var sparkCooldown: TimeInterval = 0
    private var phase: RunPhase = .title
    private var uiDirty = true
    private var failReason = ""
    private var needMore = 0

    init(model: GameModel) {
        self.model = model
        super.init()
        buildScene()
        resetRun(keepTitle: true)
    }

    func attach(to view: SCNView) {
        view.scene = scene
        view.pointOfView = cameraNode
        view.delegate = self
        view.rendersContinuously = true
        view.antialiasingMode = .multisampling4X
        view.isPlaying = true
        view.preferredFramesPerSecond = 60
        view.backgroundColor = Palette.navy
        audio.muted = model.muted
    }

    func handlePlay() {
        resetRun(keepTitle: false)
        beginCountdown()
    }

    func handleRetry() {
        resetRun(keepTitle: false)
        beginCountdown()
    }

    func handlePauseToggle() {
        if phase == .running {
            phase = .paused
            uiDirty = true
            audio.stopAll()
        } else if phase == .paused {
            phase = .running
            lastTime = nil
            uiDirty = true
        }
    }

    func setMuted(_ muted: Bool) {
        audio.muted = muted
        if muted { audio.stopAll() }
    }

    func requestLane(_ target: Int) {
        guard target == 0 || target == 1 else { return }
        guard phase == .running || phase == .title else { return }
        if swapElapsed < GameConfig.swapDuration {
            pendingLane = target
            pendingAt = now
            return
        }
        swap(to: target)
    }

    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt: Float
        if let lastTime {
            dt = min(0.05, Float(time - lastTime))
        } else {
            dt = 1.0 / 60.0
        }
        lastTime = time
        now = time

        if phase == .countdown(3) || phase == .countdown(2) || phase == .countdown(1) {
            tickCountdown(dt: TimeInterval(dt))
        }

        let running = phase == .running
        let scrolling = running || phase == .title

        if pendingLane != nil, now - pendingAt <= GameConfig.inputBuffer, swapElapsed >= GameConfig.swapDuration {
            if let pending = pendingLane {
                pendingLane = nil
                swap(to: pending)
            }
        } else if let pending = pendingLane, now - pendingAt > GameConfig.inputBuffer {
            if swapElapsed >= GameConfig.swapDuration {
                pendingLane = nil
                swap(to: pending)
            }
        }

        if swapElapsed < GameConfig.swapDuration {
            swapElapsed += TimeInterval(dt)
            let t = min(1, Float(swapElapsed / GameConfig.swapDuration))
            let eased = 1 - powf(1 - t, 3)
            laneX = swapFrom + (swapTo - swapFrom) * eased
        } else {
            laneX = swapTo
        }

        if strengthTime > 0 && running {
            strengthTime = max(0, strengthTime - TimeInterval(dt))
            if strengthTime == 0 { strengthMult = 1; uiDirty = true }
        }

        speed = GameConfig.baseSpeed
        if running {
            speed = min(GameConfig.maxSpeed, GameConfig.baseSpeed + distance * GameConfig.speedPerMeter)
            playerZ += speed * dt
            distance = playerZ * GameConfig.metersPerWorld
        } else if phase == .title {
            playerZ += 4.2 * dt
        }

        army.root.position = SCNVector3(laneX, 0, playerZ)
        army.tick(dt: dt, running: scrolling)
        world.recycle(aroundZ: playerZ)

        if running {
            spawnAhead()
            resolveCollisions()
        }

        punch = max(0, punch - dt * 3.2)
        if phase == .gameOver {
            camZoom = min(1, camZoom + dt * 1.4)
        } else {
            camZoom = max(0, camZoom - dt * 2)
        }
        sparkCooldown = max(0, sparkCooldown - TimeInterval(dt))
        placeCamera()
        audio.setPulseRate(speed: speed, running: running)

        if uiDirty {
            uiDirty = false
            pushUI()
        } else if running {
            pushDistanceOnly()
        }
    }

    private func buildScene() {
        world.build(into: scene)
        scene.rootNode.addChildNode(entitiesRoot)
        scene.rootNode.addChildNode(army.root)

        let cam = SCNCamera()
        cam.fieldOfView = 54
        cam.zNear = 0.1
        cam.zFar = 180
        cam.wantsHDR = true
        cam.bloomIntensity = 0.55
        cam.bloomThreshold = 0.65
        cam.bloomBlurRadius = 8
        cam.motionBlurIntensity = 0
        cameraNode.camera = cam
        cameraNode.name = "camera"
        scene.rootNode.addChildNode(cameraNode)
        placeCamera()
    }

    private func resetRun(keepTitle: Bool) {
        entities.forEach { $0.node.removeFromParentNode() }
        entities.removeAll()
        spawner.reset()
        playerZ = 0
        lane = 0
        laneX = GameConfig.laneX[0]
        swapFrom = laneX
        swapTo = laneX
        swapElapsed = 1
        pendingLane = nil
        armyCount = GameConfig.startArmy
        peakArmy = GameConfig.startArmy
        distance = 0
        speed = GameConfig.baseSpeed
        strengthTime = 0
        strengthMult = 1
        punch = 0
        camZoom = 0
        failReason = ""
        needMore = 0
        army.restoreScale()
        army.reset()
        lastTime = nil
        phase = keepTitle ? .title : .countdown(3)
        countdownAcc = 0
        uiDirty = true
    }

    private func beginCountdown() {
        phase = .countdown(3)
        countdownAcc = 0
        uiDirty = true
    }

    private func tickCountdown(dt: TimeInterval) {
        countdownAcc += dt
        let step = Int(countdownAcc)
        let value = max(1, 3 - step)
        if countdownAcc >= 3 {
            phase = .running
            lastTime = nil
            uiDirty = true
        } else if phase != .countdown(value) {
            phase = .countdown(value)
            uiDirty = true
        }
    }

    private func swap(to target: Int) {
        guard target != lane else { return }
        lane = target
        swapFrom = laneX
        swapTo = GameConfig.laneX[target]
        swapElapsed = 0
        audio.play("swap", volume: 0.7)
        nearMissSpark()
    }

    private func spawnAhead() {
        let events = spawner.harvest(upTo: playerZ + GameConfig.lookAhead, distance: distance)
        for event in events {
            spawn(event)
        }
        entities.removeAll { entity in
            if entity.node.position.z < playerZ - GameConfig.recycleBehind {
                entity.node.removeFromParentNode()
                return true
            }
            return false
        }
    }

    private func spawn(_ event: SpawnEvent) {
        let node: SCNNode
        let kind: WorldEntity.Kind
        switch event.piece.kind {
        case .barrier:
            node = MeshFactory.barrierStack()
            kind = .barrier
        case .pit:
            node = MeshFactory.pit()
            kind = .pit
        case .spikes:
            node = MeshFactory.spikes()
            kind = .spikes
        case .soldiers:
            node = MeshFactory.pickupCapsule(value: event.piece.value)
            kind = .soldiers
        case .strength:
            node = MeshFactory.goldOrb()
            kind = .strength
        case .enemy:
            node = MeshFactory.enemySquad(count: event.piece.value)
            kind = .enemy
        case .gate:
            node = MeshFactory.gate(count: event.piece.value)
            kind = .gate
        }
        let x: Float
        if event.piece.lane == -1 {
            x = 0
        } else {
            x = GameConfig.laneX[event.piece.lane]
        }
        node.position = SCNVector3(x, 0, event.z)
        entitiesRoot.addChildNode(node)
        entities.append(WorldEntity(kind: kind, lane: event.piece.lane, value: event.piece.value, node: node))
    }

    private func resolveCollisions() {
        for entity in entities where !entity.consumed {
            let dz = entity.node.position.z - playerZ
            if dz > GameConfig.hitDepth || dz < -0.55 { continue }
            guard entity.coversLane(lane) else { continue }
            entity.consumed = true
            hit(entity)
        }
    }

    private func hit(_ entity: WorldEntity) {
        switch entity.kind {
        case .soldiers:
            grow(by: entity.value)
            consumeNode(entity.node, burst: Palette.pickupGreen)
            audio.play("collect")
            punch = max(punch, 0.22)
        case .strength:
            strengthMult = min(2.0, strengthTime > 0 ? 2.0 : GameConfig.strengthMult)
            strengthTime = GameConfig.strengthDuration
            consumeNode(entity.node, burst: Palette.gold)
            audio.play("collect", volume: 0.9)
            punch = max(punch, 0.18)
            uiDirty = true
        case .barrier:
            damage(GameConfig.barrierTax, reason: "Army wiped")
            consumeNode(entity.node, burst: Palette.coral)
        case .spikes:
            damage(GameConfig.spikeTax, reason: "Army wiped")
            consumeNode(entity.node, burst: Palette.spike)
        case .pit:
            die(reason: "Pit fall", need: 0)
        case .enemy, .gate:
            fight(entity)
        }
    }

    private func fight(_ entity: WorldEntity) {
        let effective = Int((Float(armyCount) * strengthMult).rounded(.down))
        if effective >= entity.value {
            let tax = max(1, entity.value / 8)
            shrink(by: tax)
            scatter(entity.node)
            audio.play("fight")
            punch = max(punch, 0.5)
            spawnSparks(at: entity.node.worldPosition, color: Palette.gold)
        } else {
            needMore = max(1, entity.value - effective)
            die(reason: "Need \(needMore) more", need: needMore)
        }
    }

    private func grow(by n: Int) {
        armyCount += n
        peakArmy = max(peakArmy, armyCount)
        army.setCount(armyCount)
        uiDirty = true
    }

    private func shrink(by n: Int) {
        for _ in 0..<min(n, armyCount) { army.popOut() }
        armyCount = max(0, armyCount - n)
        army.setCount(armyCount)
        uiDirty = true
    }

    private func damage(_ tax: Int, reason: String) {
        shrink(by: tax)
        punch = max(punch, 0.28)
        if armyCount <= 0 {
            die(reason: reason, need: 0)
        }
    }

    private func die(reason: String, need: Int) {
        guard phase == .running else { return }
        failReason = reason
        needMore = need
        phase = .gameOver
        army.squash()
        audio.play("death")
        audio.stopAll()
        uiDirty = true
        let meters = Int(distance.rounded())
        DispatchQueue.main.async { [weak self] in
            self?.model.recordBest(meters)
        }
    }

    private func consumeNode(_ node: SCNNode, burst: UIColor) {
        spawnSparks(at: node.worldPosition, color: burst)
        node.runAction(.sequence([
            .group([
                .scale(to: 1.3, duration: 0.08),
                .fadeOut(duration: 0.18)
            ]),
            .removeFromParentNode()
        ]))
    }

    private func scatter(_ node: SCNNode) {
        for child in node.childNodes {
            let dx = CGFloat.random(in: -2.2...2.2)
            let dz = CGFloat.random(in: -0.4...2.4)
            child.runAction(.sequence([
                .group([
                    .moveBy(x: dx, y: 0.7, z: dz, duration: 0.4),
                    .fadeOut(duration: 0.4)
                ]),
                .removeFromParentNode()
            ]))
        }
        node.runAction(.sequence([.wait(duration: 0.45), .removeFromParentNode()]))
    }

    private func spawnSparks(at p: SCNVector3, color: UIColor) {
        let system = SCNParticleSystem()
        system.birthRate = 90
        system.emissionDuration = 0.12
        system.particleLifeSpan = 0.32
        system.particleLifeSpanVariation = 0.1
        system.particleSize = 0.07
        system.particleColor = color
        system.spreadingAngle = 80
        system.particleVelocity = 3.5
        system.particleVelocityVariation = 1.2
        system.blendMode = .additive
        scene.addParticleSystem(system, transform: SCNMatrix4MakeTranslation(p.x, p.y + 0.5, p.z))
    }

    private func nearMissSpark() {
        guard sparkCooldown <= 0, phase == .running else { return }
        let close = entities.contains { entity in
            guard !entity.consumed else { return false }
            let dz = abs(entity.node.position.z - playerZ)
            return dz < 2.4 && entity.lane != lane && (entity.kind == .barrier || entity.kind == .spikes || entity.kind == .pit)
        }
        if close {
            sparkCooldown = 0.25
            spawnSparks(at: SCNVector3(0, 0.4, playerZ + 1.2), color: Palette.teal)
        }
    }

    private func placeCamera() {
        let lean = laneX * 0.18
        let zoom = camZoom * 3.2
        let y = GameConfig.cameraHeight - camZoom * 1.4 + punch * 0.15
        let back = GameConfig.cameraBack - zoom - punch * 0.4
        cameraNode.position = SCNVector3(lean, y, playerZ - back)
        let look = SCNVector3(laneX * 0.22, 0.7, playerZ + GameConfig.cameraLookAhead - camZoom * 4)
        cameraNode.look(at: look, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
        if let cam = cameraNode.camera {
            cam.fieldOfView = CGFloat(54 + punch * 4)
        }
    }

    private func pushUI() {
        let snapshotPhase = phase
        let snapshotArmy = armyCount
        let snapshotPeak = peakArmy
        let snapshotDist = Int(distance.rounded())
        let snapshotMult = strengthMult
        let snapshotRemain = strengthTime
        let snapshotFail = failReason
        let snapshotNeed = needMore
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.model.phase = snapshotPhase
            self.model.armyCount = snapshotArmy
            self.model.peakArmy = snapshotPeak
            self.model.distance = snapshotDist
            self.model.strengthMult = snapshotMult
            self.model.strengthRemaining = snapshotRemain
            self.model.failReason = snapshotFail
            self.model.needMore = snapshotNeed
            if case .countdown(let n) = snapshotPhase {
                self.model.countdownValue = n
            }
        }
    }

    private func pushDistanceOnly() {
        let snapshotDist = Int(distance.rounded())
        let snapshotRemain = strengthTime
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if self.model.distance != snapshotDist {
                self.model.distance = snapshotDist
            }
            self.model.strengthRemaining = snapshotRemain
        }
    }
}

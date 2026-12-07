import Foundation

enum PieceKind {
    case barrier
    case pit
    case spikes
    case soldiers
    case strength
    case enemy
    case gate
}

struct Piece {
    let kind: PieceKind
    /// 0 left, 1 right, -1 both lanes
    let lane: Int
    let value: Int
}

struct SpawnEvent {
    let z: Float
    let piece: Piece
}

final class SpawnDirector {
    private var nextZ: Float = 22
    private var tutorialIndex = 0
    private var fightStreak = 0
    private var metersAtLastShop: Float = 0
    private var rng = SystemRandomNumberGenerator()

    private let tutorial: [(gap: Float, piece: Piece)] = [
        (18, Piece(kind: .soldiers, lane: 0, value: 3)),
        (12, Piece(kind: .barrier, lane: 0, value: GameConfig.barrierTax)),
        (11, Piece(kind: .soldiers, lane: 1, value: 4)),
        (13, Piece(kind: .enemy, lane: 1, value: 6)),
        (10, Piece(kind: .strength, lane: 0, value: 0)),
        (9, Piece(kind: .spikes, lane: 1, value: GameConfig.spikeTax)),
        (12, Piece(kind: .soldiers, lane: 0, value: 3)),
        (8, Piece(kind: .pit, lane: 1, value: 0)),
        (14, Piece(kind: .enemy, lane: 0, value: 8))
    ]

    func reset() {
        nextZ = 22
        tutorialIndex = 0
        fightStreak = 0
        metersAtLastShop = 0
    }

    func harvest(upTo horizonZ: Float, distance: Float) -> [SpawnEvent] {
        var events: [SpawnEvent] = []
        while nextZ < horizonZ {
            if tutorialIndex < tutorial.count {
                let beat = tutorial[tutorialIndex]
                tutorialIndex += 1
                nextZ += beat.gap
                events.append(SpawnEvent(z: nextZ, piece: beat.piece))
                if beat.piece.kind == .enemy || beat.piece.kind == .gate {
                    fightStreak += 1
                } else {
                    fightStreak = 0
                }
                continue
            }

            if distance - metersAtLastShop > GameConfig.shopEvery {
                metersAtLastShop = distance
                events.append(contentsOf: shopBeat(distance: distance))
                continue
            }

            let gap = Float.random(in: 7.5...12.5, using: &rng)
            nextZ += gap
            let piece = procedural(
                distance: distance,
                avoidFight: fightStreak >= 2 || (distance < 80 && fightStreak >= 1)
            )
            events.append(SpawnEvent(z: nextZ, piece: piece))
            if piece.kind == .enemy || piece.kind == .gate {
                fightStreak += 1
            } else {
                fightStreak = 0
            }
        }
        return events
    }

    private func shopBeat(distance: Float) -> [SpawnEvent] {
        let a = Int.random(in: 0...1, using: &rng)
        let gift = soldierGift(distance: distance)
        nextZ += 9
        let first = SpawnEvent(z: nextZ, piece: Piece(kind: .soldiers, lane: a, value: gift))
        nextZ += 6
        let secondKind: PieceKind = Bool.random(using: &rng) ? .soldiers : .strength
        let second = SpawnEvent(
            z: nextZ,
            piece: Piece(kind: secondKind, lane: 1 - a, value: secondKind == .soldiers ? gift + 1 : 0)
        )
        nextZ += 12
        let enemyVal = Int(Float(enemyCount(distance: distance)) * 1.25)
        let fight = SpawnEvent(
            z: nextZ,
            piece: Piece(kind: distance > 250 ? .gate : .enemy, lane: distance > 250 ? -1 : a, value: enemyVal)
        )
        fightStreak = 1
        return [first, second, fight]
    }

    private func procedural(distance: Float, avoidFight: Bool) -> Piece {
        if avoidFight {
            return collectOrHazard(distance: distance, forceCollect: true)
        }
        let roll = Float.random(in: 0...1, using: &rng)
        if roll < 0.28 {
            return Piece(kind: .soldiers, lane: coin(), value: soldierGift(distance: distance))
        }
        if roll < 0.38 {
            return Piece(kind: .strength, lane: coin(), value: 0)
        }
        if roll < 0.58 {
            return Piece(kind: .barrier, lane: coin(), value: GameConfig.barrierTax)
        }
        if roll < 0.70 {
            return Piece(kind: .spikes, lane: coin(), value: GameConfig.spikeTax)
        }
        if roll < 0.80 {
            return Piece(kind: .pit, lane: coin(), value: 0)
        }
        if roll < 0.90 && distance > 180 {
            return Piece(kind: .gate, lane: -1, value: enemyCount(distance: distance) + 4)
        }
        return Piece(kind: .enemy, lane: coin(), value: enemyCount(distance: distance))
    }

    private func collectOrHazard(distance: Float, forceCollect: Bool) -> Piece {
        if forceCollect {
            if Bool.random(using: &rng) {
                return Piece(kind: .soldiers, lane: coin(), value: soldierGift(distance: distance))
            }
            return Piece(kind: .strength, lane: coin(), value: 0)
        }
        return Piece(kind: .barrier, lane: coin(), value: GameConfig.barrierTax)
    }

    private func coin() -> Int { Int.random(in: 0...1, using: &rng) }

    private func soldierGift(distance: Float) -> Int {
        2 + Int.random(in: 0...3, using: &rng) + Int(distance / 140)
    }

    private func enemyCount(distance: Float) -> Int {
        min(48, 6 + Int(distance / 38) + Int.random(in: 0...3, using: &rng))
    }
}

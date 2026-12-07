import Foundation

enum GameConfig {
    static let startArmy = 5
    static let maxVisibleSoldiers = 32
    static let laneX: [Float] = [-1.72, 1.72]
    static let laneCount = 2
    static let swapDuration: TimeInterval = 0.15
    static let inputBuffer: TimeInterval = 0.08
    static let baseSpeed: Float = 14.5
    static let maxSpeed: Float = 28
    static let speedPerMeter: Float = 0.045
    static let lookAhead: Float = 46
    static let recycleBehind: Float = 14
    static let hitDepth: Float = 0.95
    static let strengthDuration: TimeInterval = 6
    static let strengthMult: Float = 1.5
    static let barrierTax = 2
    static let spikeTax = 4
    static let cameraHeight: Float = 5.4
    static let cameraBack: Float = 9.2
    static let cameraLookAhead: Float = 11
    static let segmentLength: Float = 24
    static let segmentCount = 10
    static let metersPerWorld: Float = 1.0
    static let shopEvery: Float = 18 * baseSpeed
    static let formationColSpacing: Float = 0.40
    static let formationRowSpacing: Float = 0.44
}

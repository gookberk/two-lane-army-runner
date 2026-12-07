import Combine
import Foundation
import SwiftUI

enum RunPhase: Equatable {
    case title
    case countdown(Int)
    case running
    case paused
    case gameOver
}

final class GameModel: ObservableObject {
    @Published var phase: RunPhase = .title
    @Published var armyCount: Int = GameConfig.startArmy
    @Published var peakArmy: Int = GameConfig.startArmy
    @Published var distance: Int = 0
    @Published var bestDistance: Int
    @Published var strengthMult: Float = 1
    @Published var strengthRemaining: TimeInterval = 0
    @Published var muted: Bool
    @Published var failReason: String = ""
    @Published var needMore: Int = 0
    @Published var countdownValue: Int = 3

    let engineWillReset = PassthroughSubject<Void, Never>()
    let playTapped = PassthroughSubject<Void, Never>()
    let retryTapped = PassthroughSubject<Void, Never>()
    let pauseToggled = PassthroughSubject<Void, Never>()

    init() {
        bestDistance = UserDefaults.standard.integer(forKey: "bestDistance")
        muted = UserDefaults.standard.bool(forKey: "muted")
    }

    var strengthActive: Bool { strengthRemaining > 0 && strengthMult > 1.01 }

    func play() {
        failReason = ""
        needMore = 0
        playTapped.send()
    }

    func retry() {
        failReason = ""
        needMore = 0
        retryTapped.send()
    }

    func togglePause() {
        pauseToggled.send()
    }

    func toggleMute() {
        muted.toggle()
        UserDefaults.standard.set(muted, forKey: "muted")
    }

    func recordBest(_ meters: Int) {
        if meters > bestDistance {
            bestDistance = meters
            UserDefaults.standard.set(meters, forKey: "bestDistance")
        }
    }
}

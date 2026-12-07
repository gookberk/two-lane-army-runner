import AVFoundation
import Foundation

final class AudioController {
    private var players: [String: AVAudioPlayer] = [:]
    private var pulse: AVAudioPlayer?
    var muted = false

    init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        load("swap")
        load("collect")
        load("fight")
        load("death")
        loadPulse()
    }

    func play(_ name: String, volume: Float = 1) {
        guard !muted else { return }
        guard let p = players[name] else { return }
        p.volume = volume
        p.currentTime = 0
        p.play()
    }

    func setPulseRate(speed: Float, running: Bool) {
        guard !muted, running else {
            pulse?.pause()
            return
        }
        guard let pulse else { return }
        pulse.enableRate = true
        pulse.rate = min(1.8, 0.85 + speed / 40)
        pulse.volume = 0.22
        if !pulse.isPlaying { pulse.play() }
    }

    func stopAll() {
        pulse?.pause()
    }

    private func load(_ name: String) {
        if let url = Bundle.main.url(forResource: name, withExtension: "wav") {
            players[name] = try? AVAudioPlayer(contentsOf: url)
            players[name]?.prepareToPlay()
        }
    }

    private func loadPulse() {
        if let url = Bundle.main.url(forResource: "pulse", withExtension: "wav") {
            pulse = try? AVAudioPlayer(contentsOf: url)
            pulse?.numberOfLoops = -1
            pulse?.enableRate = true
            pulse?.prepareToPlay()
        }
    }
}

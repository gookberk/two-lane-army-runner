import SwiftUI

struct TitleOverlay: View {
    @ObservedObject var model: GameModel

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Text("TWO-LANE")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .tracking(6)
                .foregroundStyle(Palette.tealSwift)
            Text("ARMY RUNNER")
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundStyle(Palette.creamSwift)
                .multilineTextAlignment(.center)
            Text("Swap lanes. Grow the army.\nWin the count.")
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .foregroundStyle(Palette.creamSwift.opacity(0.72))
                .multilineTextAlignment(.center)

            Button(action: model.play) {
                Text("PLAY")
                    .font(.system(size: 20, weight: .heavy, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white)
                    .frame(maxWidth: 260)
                    .padding(.vertical, 16)
                    .background(Palette.coralSwift, in: Capsule())
            }
            .padding(.top, 8)

            if model.bestDistance > 0 {
                Text("Best  \(model.bestDistance)m")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.goldSwift)
            }

            Text("Swipe or tap a lane  ·  A / D")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(Palette.creamSwift.opacity(0.45))
                .padding(.top, 6)
            Spacer()
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .background(Palette.navySwift.opacity(0.28))
    }
}

struct CountdownOverlay: View {
    let value: Int

    var body: some View {
        Text("\(value)")
            .font(.system(size: 96, weight: .heavy, design: .rounded))
            .foregroundStyle(Palette.creamSwift)
            .shadow(color: Palette.tealSwift.opacity(0.5), radius: 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .allowsHitTesting(false)
    }
}

struct PauseOverlay: View {
    @ObservedObject var model: GameModel

    var body: some View {
        VStack(spacing: 18) {
            Text("PAUSED")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(Palette.inkSwift)
            Text("\(model.distance)m  ·  army \(model.armyCount)")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(Palette.inkSwift.opacity(0.6))

            Button(action: model.togglePause) {
                Text("RESUME")
                    .font(.system(size: 17, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Palette.coralSwift, in: Capsule())
            }

            Button(action: model.toggleMute) {
                Label(model.muted ? "Sound off" : "Sound on", systemImage: model.muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.inkSwift)
            }
        }
        .padding(28)
        .frame(maxWidth: 300)
        .background(Palette.creamSwift, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.navySwift.opacity(0.55))
    }
}

struct GameOverOverlay: View {
    @ObservedObject var model: GameModel

    var body: some View {
        VStack(spacing: 0) {
            Text("GAME OVER")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(Palette.inkSwift)
                .padding(.top, 8)

            Capsule()
                .fill(Palette.goldSwift)
                .frame(width: 72, height: 3)
                .padding(.top, 10)
                .padding(.bottom, 18)

            if !model.failReason.isEmpty {
                Text(model.failReason)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.coralSwift)
                    .padding(.bottom, 10)
            }

            statRow(system: "location.fill", title: "Distance", value: "\(model.distance)m")
            Divider().overlay(Palette.inkSwift.opacity(0.12))
            statRow(system: "person.3.fill", title: "Peak army", value: "\(model.peakArmy)")

            Button(action: model.retry) {
                Text("RETRY")
                    .font(.system(size: 18, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Palette.coralSwift, in: Capsule())
            }
            .padding(.top, 22)
        }
        .padding(28)
        .frame(maxWidth: 320)
        .background(Palette.creamSwift, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.navySwift.opacity(0.45))
    }

    private func statRow(system: String, title: String, value: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: system)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Palette.inkSwift.opacity(0.75))
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Palette.inkSwift.opacity(0.45))
                Text(value)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(Palette.inkSwift)
            }
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

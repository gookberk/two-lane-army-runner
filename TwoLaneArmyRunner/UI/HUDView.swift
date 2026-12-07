import SwiftUI

struct HUDView: View {
    @ObservedObject var model: GameModel

    var body: some View {
        VStack {
            HStack(alignment: .top) {
                Color.clear.frame(width: 44, height: 36)
                Spacer()
                Text("\(model.distance)m")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.creamSwift.opacity(0.85))
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)

            if model.strengthActive {
                HStack(spacing: 8) {
                    Circle()
                        .fill(Palette.goldSwift)
                        .frame(width: 8, height: 8)
                    Text(String(format: "×%.1f  %.0fs", model.strengthMult, model.strengthRemaining))
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(Palette.inkSwift)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(Palette.goldSwift, in: Capsule())
                .padding(.top, 8)
            }

            Spacer()
        }
        .allowsHitTesting(false)
    }
}

struct PauseButton: View {
    @ObservedObject var model: GameModel

    var body: some View {
        VStack {
            HStack {
                Button {
                    model.togglePause()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Palette.creamSwift.opacity(0.12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Palette.goldSwift.opacity(0.85), lineWidth: 1.4)
                            )
                        Image(systemName: "pause")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Palette.creamSwift)
                    }
                    .frame(width: 44, height: 36)
                }
                .accessibilityLabel("Pause")
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            Spacer()
        }
    }
}

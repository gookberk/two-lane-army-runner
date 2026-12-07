import SwiftUI

struct ContentView: View {
    @StateObject private var model = GameModel()

    var body: some View {
        ZStack {
            Palette.navySwift.ignoresSafeArea()
            GameSceneView(model: model)
                .ignoresSafeArea()

            if model.phase == .running || model.phase == .paused {
                HUDView(model: model)
            }
            if model.phase == .running {
                PauseButton(model: model)
            }

            switch model.phase {
            case .title:
                TitleOverlay(model: model)
            case .countdown(let n):
                CountdownOverlay(value: n)
            case .paused:
                PauseOverlay(model: model)
            case .gameOver:
                GameOverOverlay(model: model)
            case .running:
                EmptyView()
            }
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}

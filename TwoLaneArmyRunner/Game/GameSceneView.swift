import Combine
import SceneKit
import SwiftUI
import UIKit

final class RunnerSCNView: SCNView {
    var onLane: ((Int) -> Void)?
    var onPause: (() -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        becomeFirstResponder()
    }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var handled = false
        for press in presses {
            switch press.key?.keyCode {
            case .keyboardA, .keyboardLeftArrow:
                onLane?(0); handled = true
            case .keyboardD, .keyboardRightArrow:
                onLane?(1); handled = true
            case .keyboardSpacebar, .keyboardEscape:
                onPause?(); handled = true
            default:
                break
            }
        }
        if !handled {
            super.pressesBegan(presses, with: event)
        }
    }
}

struct GameSceneView: UIViewRepresentable {
    @ObservedObject var model: GameModel

    func makeCoordinator() -> Coordinator {
        Coordinator(model: model)
    }

    func makeUIView(context: Context) -> RunnerSCNView {
        let view = RunnerSCNView()
        let coordinator = context.coordinator
        view.autoenablesDefaultLighting = false
        coordinator.engine.attach(to: view)
        view.onLane = { lane in coordinator.engine.requestLane(lane) }
        view.onPause = { coordinator.engine.handlePauseToggle() }

        let swipeLeft = UISwipeGestureRecognizer(target: coordinator, action: #selector(Coordinator.swipeLeft))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)

        let swipeRight = UISwipeGestureRecognizer(target: coordinator, action: #selector(Coordinator.swipeRight))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)

        let tap = UITapGestureRecognizer(target: coordinator, action: #selector(Coordinator.tapped(_:)))
        view.addGestureRecognizer(tap)

        coordinator.bind(model: model)
        return view
    }

    func updateUIView(_ uiView: RunnerSCNView, context: Context) {
        context.coordinator.engine.setMuted(model.muted)
    }

    final class Coordinator {
        let engine: GameEngine
        private var bag: [AnyCancellable] = []

        init(model: GameModel) {
            engine = GameEngine(model: model)
        }

        func bind(model: GameModel) {
            bag.removeAll()
            bag.append(model.playTapped.sink { [weak self] in self?.engine.handlePlay() })
            bag.append(model.retryTapped.sink { [weak self] in self?.engine.handleRetry() })
            bag.append(model.pauseToggled.sink { [weak self] in self?.engine.handlePauseToggle() })
        }

        @objc func swipeLeft() { engine.requestLane(0) }
        @objc func swipeRight() { engine.requestLane(1) }

        @objc func tapped(_ rec: UITapGestureRecognizer) {
            guard let view = rec.view else { return }
            let x = rec.location(in: view).x
            engine.requestLane(x < view.bounds.midX ? 0 : 1)
        }
    }
}

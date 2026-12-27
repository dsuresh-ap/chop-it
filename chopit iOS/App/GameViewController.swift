import SpriteKit
import SwiftUI
import UIKit

class GameViewController: UIViewController {
    private var kitchen: KitchenScene?

    override func viewDidLoad() {
        super.viewDidLoad()
        (view as? SKView)?.isMultipleTouchEnabled = true
        view.backgroundColor = Palette.wall
    }

    /// The kitchen opens once the real size is known, so its first pictures are drawn sharp.
    private func openKitchen() {
        guard kitchen == nil, view.window != nil, let skView = view as? SKView else { return }
        let scene = KitchenScene(size: skView.bounds.size)
        scene.onParentsCorner = { [weak self] in self?.showParentsCorner() }
        skView.presentScene(scene)
        kitchen = scene
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AgeSignal.askIfRequired(in: self)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        openKitchen()
        kitchen?.safeInsets = view.safeAreaInsets
    }

    private func showParentsCorner() {
        guard presentedViewController == nil else { return }
        let host = UIHostingController(rootView: ParentsCornerView(onDone: { [weak self] in
            self?.dismiss(animated: true)
            self?.kitchen?.parentsCornerClosed()
        }, onLeaveGate: { [weak self] in          // backing out must not wake a sleeping kitchen
            self?.dismiss(animated: true)
        }))
        host.modalPresentationStyle = .fullScreen
        host.modalTransitionStyle = .crossDissolve
        present(host, animated: true)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        traitCollection.userInterfaceIdiom == .phone ? .landscape : .all
    }

    override var prefersStatusBarHidden: Bool { true }
    /// The first swipe from an edge only wakes the home bar, so a stray hand does not leave the game.
    /// Do not also hide the home bar (`prefersHomeIndicatorAutoHidden`): that switches this protection off.
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
}

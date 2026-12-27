import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        // Keeps touch targets a sensible size in resizable iPad windows.
        windowScene.sizeRestrictions?.minimumSize = CGSize(width: 520, height: 400)
    }

    func sceneDidBecomeActive(_ scene: UIScene) { SoundPlayer.shared.resume() }
    func sceneWillResignActive(_ scene: UIScene) { SoundPlayer.shared.pause() }
}

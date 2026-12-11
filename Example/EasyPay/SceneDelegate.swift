import UIKit
 
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
 
    var window: UIWindow?
 
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }
 
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
 
        guard let viewController = storyboard.instantiateInitialViewController() else {
            fatalError("Could not load initial view controller from Main.storyboard")
        }
 
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = viewController
 
        self.window = window
        window.makeKeyAndVisible()
    }
}

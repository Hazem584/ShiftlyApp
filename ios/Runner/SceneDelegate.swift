import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  static var protectBudget = false
  private var cover: UIView?

  override func sceneWillResignActive(_ scene: UIScene) {
    if Self.protectBudget, cover == nil,
       let window = (scene as? UIWindowScene)?.windows.first(where: { $0.isKeyWindow }) {
      let view = UIView(frame: window.bounds)
      view.backgroundColor = .systemBackground
      view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      window.addSubview(view)
      cover = view
    }
    super.sceneWillResignActive(scene)
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    cover?.removeFromSuperview()
    cover = nil
    super.sceneDidBecomeActive(scene)
  }
}

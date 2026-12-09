////
////  GameViewController.swift
////  green
////
////  Created by khaled on 29/01/1446 AH.
////
//
//import UIKit
//import SpriteKit
//import GameplayKit
//
//class GameViewController: UIViewController {
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        if let view = self.view as! SKView? {
//            // Load the SKScene from 'GameScene.sks'
//            if let scene = SKScene(fileNamed: "GameScene") {
//                // Set the scale mode to scale to fit the window
//                scene.scaleMode = .aspectFill
//                
//                // Present the scene
//                view.presentScene(scene)
//            }
//            
//            view.ignoresSiblingOrder = true
//            
//            view.showsFPS = true
//            view.showsNodeCount = true
//        }
//    }
//
//    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
//        if UIDevice.current.userInterfaceIdiom == .phone {
//            return .allButUpsideDown
//        } else {
//            return .all
//        }
//    }
//
//    override var prefersStatusBarHidden: Bool {
//        return true
//    }
//}




//import UIKit
//import SpriteKit
//
//class GameViewController: UIViewController {
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        
//        if let view = self.view as! SKView? {
//            // Create the Main Menu Scene with the size of the view
//            let mainMenuScene = MainMenuScene(size: CGSize(width: 932, height: 430))
//            // Set the scale mode to adjust to different screen sizes
//            mainMenuScene.scaleMode = .aspectFill
//            mainMenuScene.scaleMode = .aspectFit
//            
//            // Present the scene
//            view.presentScene(mainMenuScene)
//            
//            view.ignoresSiblingOrder = true
//            view.showsFPS = true
//            view.showsNodeCount = true
//        }
//    }
//
//    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
//        if UIDevice.current.userInterfaceIdiom == .phone {
//            return .allButUpsideDown
//        } else {
//            return .all
//        }
//    }
//
//    override var prefersStatusBarHidden: Bool {
//        return true
//    }
//}


import UIKit
import SpriteKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let view = self.view as! SKView? {
            // Get the screen size and aspect ratio
            let screenSize = UIScreen.main.bounds.size
            let aspectRatio = screenSize.width / screenSize.height
            
            // Set a base size (like 16:9), then adjust for other aspect ratios
            let baseWidth: CGFloat = 932
            let _: CGFloat = 430
            
            // Adjust height based on the device's aspect ratio
            let adjustedHeight = baseWidth / aspectRatio
            
            // Create the Main Menu Scene with the adjusted size
            let mainMenuScene = MainMenuScene(size: CGSize(width: baseWidth, height: adjustedHeight))
            
            // Use a suitable scale mode
            mainMenuScene.scaleMode = .resizeFill
            
            // Present the scene
            view.presentScene(mainMenuScene)
            
            view.ignoresSiblingOrder = true
//            view.showsFPS = true
//            view.showsNodeCount = true
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .phone {
            return .allButUpsideDown
        } else {
            return .all
        }
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}

////
////  AppDelegate.swift
////  green
////
////  Created by khaled on 29/01/1446 AH.
////
//
//import UIKit
//
//@main
//class AppDelegate: UIResponder, UIApplicationDelegate {
//
//    var window: UIWindow?
//
//
//    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
//        // Override point for customization after application launch.
//        return true
//    }
//
//    func applicationWillResignActive(_ application: UIApplication) {
//        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
//        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
//    }
//
//    func applicationDidEnterBackground(_ application: UIApplication) {
//        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
//    }
//
//    func applicationWillEnterForeground(_ application: UIApplication) {
//        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
//    }
//
//    func applicationDidBecomeActive(_ application: UIApplication) {
//        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
//    }
//
//
//}
//

import UIKit
import SpriteKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?
    var skView: SKView?

    func applicationDidFinishLaunching(_ application: UIApplication) {
        // Initialize window and root view controller
        window = UIWindow(frame: UIScreen.main.bounds)
        let viewController = UIViewController()
        skView = SKView(frame: window!.bounds)
        viewController.view = skView
        window?.rootViewController = viewController
        window?.makeKeyAndVisible()
        
        // Present the main menu scene
        presentMainMenu()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // Handle app entering the background (save state if needed)
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        // Restart game or reset to main menu
        resetToMainMenu()
    }

    func presentMainMenu() {
        // Create and present the Main Menu Scene
        if let view = skView {
            let screenSize = UIScreen.main.bounds.size
            let aspectRatio = screenSize.width / screenSize.height
            
            let baseWidth: CGFloat = 932
            let adjustedHeight = baseWidth / aspectRatio
            
            let mainMenuScene = MainMenuScene(size: CGSize(width: baseWidth, height: adjustedHeight))
            mainMenuScene.scaleMode = .resizeFill
            
            view.presentScene(mainMenuScene)
            
            view.ignoresSiblingOrder = true

        }
    }

    func resetToMainMenu() {
        // Reset the game to the main menu
        presentMainMenu()
    }
}

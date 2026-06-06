//
//  AppDelegate.swift
//  ttgrouptranscribe
//
//  Created by Sonjoy Borkakoty on 29/11/22.
//

import UIKit
import FirebaseCore

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        FirebaseApp.configure()
        
        //UserDefaults.standard.set(false, forKey: "NSQuitAlwaysKeepsWindows")
        
        let newNavBarAppearance = navBarAppearanceGT(backgroundColorString: "#F7F3FA", contentColorString: "#1C1C1E")
                
        let appearance = UINavigationBar.appearance()
        appearance.scrollEdgeAppearance = newNavBarAppearance
        appearance.compactAppearance = newNavBarAppearance
        appearance.standardAppearance = newNavBarAppearance
        appearance.prefersLargeTitles = false
        if #available(iOS 15.0, *) {
            appearance.compactScrollEdgeAppearance = newNavBarAppearance
        }
        
        //leaveConversation()
        
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        
        print("applicationWillTerminate")
        //leaveConversation()
    }
    
    func leaveConversation() {
        
        let conversationChatViewModel = ConversationChatViewModel()
        
        let timestamp = NSDate().timeIntervalSince1970
        let myTimeInterval = TimeInterval(timestamp)
        let time = NSDate(timeIntervalSince1970: TimeInterval(myTimeInterval))
        
        conversationChatViewModel.leaveConversation(conversationcode: getConversationCodeGT(), username: getUserNameGT(), uuid: UIDevice.current.identifierForVendor!.uuidString, resignedat: time){ success, err in
            if let err = err {
                print("Error writing document in leaveConversation: \(err)")
                return
            }
            
            print("leaveConversation(conversationcode: \(getConversationCodeGT()), username: \(getUserNameGT()), uuid: \(UIDevice.current.identifierForVendor!.uuidString), resignedat: \(time))")
        }
    }
    
    @available(iOS 13.0, *)
    func navBarAppearanceGT(backgroundColorString: String?, contentColorString: String?) -> UINavigationBarAppearance {
        
        let navBarAppearanceGT = UINavigationBarAppearance()
        
        navBarAppearanceGT.configureWithOpaqueBackground()
        navBarAppearanceGT.backgroundColor = UIColor(hex: backgroundColorString!)!
        navBarAppearanceGT.shadowColor = .clear
        navBarAppearanceGT.shadowImage = UIImage()
        
        // Apply white colored normal and large titles.
        navBarAppearanceGT.titleTextAttributes = [
            NSAttributedString.Key.foregroundColor : UIColor(hex: contentColorString!)!, NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .title2)]
        navBarAppearanceGT.largeTitleTextAttributes = [
            NSAttributedString.Key.foregroundColor : UIColor(hex: contentColorString!)!, NSAttributedString.Key.font: UIFont.preferredFont(forTextStyle: .title1)]
        
        return navBarAppearanceGT
    }
}


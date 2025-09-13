//
//   AppDelegate.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import ObjectiveC
import UIKit
import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
           FirebaseApp.configure()
        // Setup notifications, background tasks
        return true
    }
}

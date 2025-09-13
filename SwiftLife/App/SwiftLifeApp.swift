//
//  SwiftLifeApp.swift
//  SwiftLife
//
//  Created by Roaa Hazem on 28/08/2025.
//

import SwiftUI

@main
struct SwiftLifeApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

//
//  BellTrackApp.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI
import CoreData

@main
struct BellTrackApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

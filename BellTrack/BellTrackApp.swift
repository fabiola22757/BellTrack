//
//  BellTrackApp.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI

@main
struct BellTrackApp: App {
    @StateObject private var authVM = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            if authVM.estaAutenticado {
                HomeView()
                    .environmentObject(authVM)
            } else {
                LoginView()
                    .environmentObject(authVM)
            }
        }
    }
}

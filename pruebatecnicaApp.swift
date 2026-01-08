//
//  pruebatecnicaApp.swift
//  pruebatecnica
//
//  Created by Edward Rodriguez on 6/01/26.
//

import SwiftUI

@main
struct pruebatecnicaApp: App {
    @StateObject private var session = AppSession.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isAuthenticated {
                    HomeView()
                } else {
                    AuthScreen()
                }
            }
            .environmentObject(session)
            .task {
                // On app launch, refresh session to decide initial root.
                await session.refresh()
            }
        }
    }
}

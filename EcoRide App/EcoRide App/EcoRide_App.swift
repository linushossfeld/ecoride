//
//  EcoRide_App.swift
//  EcoRide App
//
//  Created by Linus on 31.10.25.
//

import SwiftUI
import SwiftData

@main
struct EcoRide_App: App {
    @StateObject private var locationService = LocationService()
    @StateObject private var userStore = UserStore()

    var body: some Scene {
        WindowGroup {
            if !userStore.hasUser {
                CreateUserView()
                    .environmentObject(userStore)
            } else {
                ContentView()
                    .environmentObject(locationService)
                    .environmentObject(userStore)
            }
        }
        .modelContainer(for: [Bike.self, Place.self])
    }
}

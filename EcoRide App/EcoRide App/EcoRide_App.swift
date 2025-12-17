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

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(locationService)
        }
        .modelContainer(for: Bike.self)
        .modelContainer(for: Place.self)
    }
}

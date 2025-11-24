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

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Bike.self)
    }
}

//
//  SettingsStore.swift
//  EcoRide App
//
//  Created by Linus on 04.11.25.
//
import SwiftUI
import Combine

enum AlgorithmType: String, Codable, CaseIterable {
    case astar
    case shortestPath
    case eco
    case best
}

final class SettingsStore: ObservableObject {
    @AppStorage("lang") var lang: String = "en"
    
    @AppStorage("algotype") private var algotypeRaw: String = AlgorithmType.eco.rawValue
    
    var algorithmType: AlgorithmType {
        get { AlgorithmType(rawValue: algotypeRaw) ?? .eco }
        set { algotypeRaw = newValue.rawValue }
    }
}

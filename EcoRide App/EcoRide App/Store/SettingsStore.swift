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
    case eco
}

extension AlgorithmType {
    var displayName: String {
        switch self {
        case .astar: return "Shortest"
        case .eco: return "EcoRide"
        }
    }
}

final class SettingsStore: ObservableObject {
    @AppStorage("lang") var lang: Lang = .en
    
    @AppStorage("algotype") private var algotypeRaw: String = AlgorithmType.astar.rawValue
    
    var algorithmType: AlgorithmType {
        get { AlgorithmType(rawValue: algotypeRaw) ?? .eco }
        set { algotypeRaw = newValue.rawValue }
    }
}

enum Lang: String, Codable, CaseIterable {
    case en
    case de
    
    var displayName: String {
        switch self {
        case .en: 
            return "English"
        case .de: 
            return "Deutsch"
        }
    }
}

//
//  User.swift
//  EcoRide App
//
//  Created by Linus on 02.12.25.
//
import SwiftData

struct User: Codable {
    var name: String
    var height: Int //cm
    var weight: Int //kg
    var level: ExperienceLevel
}

enum ExperienceLevel: String, Codable, CaseIterable {
    case beginner
    case intermediate
    case advanced
    
    var displayName: String {
        switch self {
        case .beginner:
            return "Beginner"
        case .intermediate: 
            return "Intermediate"
        case .advanced: 
            return "Advanced"
        }
    }
}

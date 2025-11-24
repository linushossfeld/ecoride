//
//  Bike.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import SwiftData
import Foundation

@Model
final class Bike {
    var name: String
    var brand: String
    var type: BikeType
    
    /// Motorleistung in Watt
    var output: Int
    
    /// Akkukapazität in Wh
    var batteryCapacityWh: Int
    
    /// Geschätzter Akku-Gesundheitszustand (0–100 %)
    var batteryHealthPercent: Double
    
    /// Gesamtkilometer, die mit diesem Bike gefahren wurden
    var totalDistanceKm: Double
    
    /// Zeitpunkt der Erstellung (für Historie)
    var createdAt: Date
    var updatedAt: Date
    
    init(
        name: String,
        brand: String,
        type: BikeType,
        output: Int,
        batteryCapacityWh: Int,
        batteryHealthPercent: Double = 100,
        totalDistanceKm: Double = 0,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.name = name
        self.brand = brand
        self.type = type
        self.output = output
        self.batteryCapacityWh = batteryCapacityWh
        self.batteryHealthPercent = batteryHealthPercent
        self.totalDistanceKm = totalDistanceKm
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum BikeType: String, CaseIterable, Codable {
    case pedelec
    case ebike
    
    var displayName: String {
        switch self {
        case .pedelec: return "Pedelec"
        case .ebike:   return "E-Bike"
        }
    }
}

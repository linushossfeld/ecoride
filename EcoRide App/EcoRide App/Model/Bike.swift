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
    // MARK: - Basic
    var name: String
    var brand: String
    var type: BikeType

    // MARK: - Technical
    var weight: Double               // kg
    var wheelRadius: Double          // mm oder Zoll – je nach App-Definition
    var wheelWidth: Double           // mm

    // MARK: - Motor
    var motorVolt: Int
    var motorWatt: Int               // Nennleistung
    var torque: Int

    // MARK: - Battery
    var batteryCapacityWh: Int
    var batteryVolt: Int

    /// Automatische Berechnung der Kapazität in Wh.
    var batteryAmpH: Double {
        Double(batteryCapacityWh) / Double(batteryVolt)
    }

    // MARK: - Init
    init(
        name: String,
        brand: String,
        type: BikeType,

        weight: Double,
        wheelRadius: Double,
        wheelWidth: Double,

        motorVolt: Int,
        motorWatt: Int,
        torque: Int, //nm

        batteryCapacityWh: Int,
        batteryVolt: Int
    ) {
        self.name = name
        self.brand = brand
        self.type = type

        self.weight = weight
        self.wheelRadius = wheelRadius
        self.wheelWidth = wheelWidth

        self.motorVolt = motorVolt
        self.motorWatt = motorWatt
        self.torque = torque

        self.batteryCapacityWh = batteryCapacityWh
        self.batteryVolt = batteryVolt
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

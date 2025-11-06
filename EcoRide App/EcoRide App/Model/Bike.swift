//
//  Bike.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import Foundation

struct Bike: Identifiable {
    let id = UUID()
    var name : String
    var type : BikeType
    var output : Int //In watt
    var batteryWattage : Int //In watt per hour
    
}

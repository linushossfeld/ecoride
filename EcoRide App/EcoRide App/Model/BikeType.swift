//
//  BikeType.swift
//  EcoRide App
//
//  Created by Linus on 03.11.25.
//
import Foundation

public enum BikeType: String, Codable {
    case pedelec    //Assisted, 27 km/h max.
    case ebike      //Assisted and auto. Needs registration
}

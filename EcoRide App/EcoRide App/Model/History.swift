//
//  History.swift
//  EcoRide App
//
//  Created by Linus on 17.11.25.
//
import SwiftData
import Foundation

@Model
final class History {
    /// Anzeigename (z.B. aus Suche oder Place.name)
    var name: String
    
    /// Zeitpunkt, wann das Ziel genutzt wurde
    var visitedAt: Date
    
    /// Geographische Koordinaten des angefahrenen Ziels
    var latitude: Double
    var longitude: Double
    
    /// Optionaler Bezug auf einen gespeicherten Place (falls vorhanden)
    var place: Place?
    
    init(
        name: String,
        visitedAt: Date = .now,
        latitude: Double,
        longitude: Double,
        place: Place? = nil
    ) {
        self.name = name
        self.visitedAt = visitedAt
        self.latitude = latitude
        self.longitude = longitude
        self.place = place
    }
}



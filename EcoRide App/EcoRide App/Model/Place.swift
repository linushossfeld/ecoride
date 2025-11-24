//
//  Place.swift
//  EcoRide App
//
//  Model for saved places
//
//  Created by Linus on 11.11.25.
//
import SwiftData

@Model
final class Place {
    var name: String
    var type: PlaceType
    
    /// Geographische Koordinaten
    var latitude: Double
    var longitude: Double
    
    /// Logische Farbe für die UI, wird später nach SwiftUI.Color gemappt
    var colorTag: PlaceColor
    
    init(
        name: String,
        type: PlaceType,
        latitude: Double,
        longitude: Double,
        colorTag: PlaceColor = .default
    ) {
        self.name = name
        self.type = type
        self.latitude = latitude
        self.longitude = longitude
        self.colorTag = colorTag
    }
}

enum PlaceType: String, CaseIterable, Codable {
    case work
    case home
    case school
    case university
    case parents
    case grandparents
    case other
    
    var displayName: String {
        switch self {
        case .work:        return "Work"
        case .home:        return "Home"
        case .school:      return "School"
        case .university:  return "University"
        case .parents:     return "Parents"
        case .grandparents:return "Grandparents"
        case .other:       return "Other"
        }
    }
}

/// Nur für Farben – wird im UI in eine echte SwiftUI.Color gemappt
enum PlaceColor: String, Codable, CaseIterable {
    case `default`
    case blue
    case green
    case orange
    case red
}

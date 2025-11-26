//
//  Color.swift
//  EcoRide App
//
//  Created by Linus on 20.11.25.
//
// z.B. in einer Datei UI/Colors.swift
import SwiftUI

extension PlaceColor {
    var swiftUIColor: Color {
        switch self {
        case .default: return .gray
        case .blue:    return .blue
        case .green:   return .green
        case .orange:  return .orange
        case .red:     return .red
        }
    }
}


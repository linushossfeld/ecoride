//
//  RoutingAlgorithm.swift
//  EcoRide App
//
//  Created by Linus on 27.11.25.
//

import Foundation
import MapKit

struct RoutePlanningResult {
    /// Geometrie der Route
    let polyline: MKPolyline
    
    /// Gesamtdistanz der Route in Metern
    let distance: Double
    
    /// Welcher Algorithmus die Route berechnet hat
    let algorithm: AlgorithmType
}

protocol RoutingAlgorithm {
    var type: AlgorithmType { get }

    func calculateRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        completion: @escaping (Result<RoutePlanningResult, Error>) -> Void
    )
}

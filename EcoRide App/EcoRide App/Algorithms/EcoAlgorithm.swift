//
//  EcoAlgorithm.swift
//  EcoRide App
//
//  Created by Linus on 27.11.25.
//

import Foundation
import MapKit

final class EcoAlgorithm: RoutingAlgorithm {
    
    let type: AlgorithmType = .eco

    func calculateRoute(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D,
        completion: @escaping (Result<RoutePlanningResult, Error>) -> Void
    ) {
        // TODO: Eigene Eco-Implementierung (Akkuverbrauch etc.)
        return
        
    }

}

/*
 Kanten bekommen als Kosten "Energiekosten" statt Distanzkosten.
 Nutze Dijkstra statt A*, denn eine Energie-Heuristik zu berechnen grenzt an Wahrsagen.
 Die Energiekosten einer Kante sind abhängig von der Steigung, der Anzahl Ampeln(bzw. ob start oder ziel eine Ampel beinhalten) und des Untergrundes. Zusätzlich können noch Kosten für Geschwindigkeitsbegrenzung hinzugefügt werden. Weitere Kosten sind konstant, da wir von einer fest gewählten Geschwindigkeit, Gewicht und Reifengrößen ausgehen.
 
 CostE = CostMaterial + CostSignal + CostGradient
 */
